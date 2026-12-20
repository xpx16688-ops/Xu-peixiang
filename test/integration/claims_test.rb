require "test_helper"

class ClaimsTest < ActionDispatch::IntegrationTest
  test "guests are redirected to login for every claim route" do
    item = items(:umbrella)
    claim = claims(:umbrella_sighting)

    get claims_path
    assert_redirected_to login_path
    get claim_path(claim)
    assert_redirected_to login_path
    get new_claim_path
    assert_redirected_to login_path
    get edit_claim_path(claim)
    assert_redirected_to login_path

    assert_no_difference "Claim.count" do
      post claims_path, params: { claim: { item_id: item.id, message: "Guest claim" } }
    end
    assert_redirected_to login_path

    patch claim_path(claim), params: { claim: { status: "approved" } }
    assert_redirected_to login_path

    delete claim_path(claim)
    assert_redirected_to login_path
  end

  test "signed in user can list claims in the Turbo Frame with filters and pagination" do
    sign_in_as(users(:maya))
    get claims_path

    assert_response :success
    assert_select 'turbo-frame#claims_list[data-turbo-action="advance"]'
    assert_select ".claim-card", count: 2
    assert_select 'form.search-form--claims[data-controller="search-form"][data-turbo-frame="claims_list"]'
    assert_select 'turbo-frame#claims_list form.search-form--claims[data-turbo-frame="claims_list"]'
    assert_select 'select[data-action="change->search-form#submit"]', count: 3
    assert_select 'turbo-frame#claims_list a[data-turbo-frame="_top"]', count: 4

    get claims_path(status: "approved")
    assert_select ".claim-card", count: 1
    assert_select ".claim-card__title", text: "Student ID card"

    get claims_path(item_id: items(:umbrella).id)
    assert_select ".claim-card", count: 1
    assert_select ".claim-card__title", text: "Black foldable umbrella"

    get claims_path(status: "pending", item_id: items(:id_card).id)
    assert_response :success
    assert_select ".claim-card", count: 0
    assert_select ".empty-state"

    get claims_path(per_page: 1, page: 2)
    assert_select ".claim-card", count: 1
    assert_select ".pagination"
  end

  test "signed in user can open claim show, new, and edit pages" do
    sign_in_as(users(:maya))
    claim = claims(:umbrella_sighting)

    get claim_path(claim)
    assert_response :success
    assert_select "h1", text: "Black foldable umbrella"
    assert_select ".detail-description", text: /similar umbrella at the library front desk/
    assert_select "button", text: "Approve claim"

    get new_claim_path(item_id: items(:umbrella).id)
    assert_response :success
    assert_select "select[name='claim[item_id]']"
    assert_select "textarea[name='claim[message]']"

    get edit_claim_path(claim)
    assert_response :success
    assert_select "select[name='claim[status]']"
  end

  test "signed in user can create a claim and cannot spoof the claimant" do
    sign_in_as(users(:desk))

    assert_difference "Claim.count", 1 do
      post claims_path, params: {
        claim: {
          item_id: items(:umbrella).id,
          message: "The front desk has a matching umbrella.",
          claimant_id: users(:maya).id
        }
      }
    end

    created = Claim.order(:id).last
    assert_redirected_to claim_path(created)
    assert_equal users(:desk), created.claimant
    assert_equal "pending", created.status
    follow_redirect!
    assert_select ".flash--notice", text: /successfully submitted/i
  end

  test "invalid create returns 422 with field errors and retained values" do
    sign_in_as(users(:desk))
    item = items(:umbrella)

    assert_no_difference "Claim.count" do
      post claims_path, params: { claim: { item_id: item.id, message: "" } }
    end

    assert_response :unprocessable_entity
    assert_select ".form-errors", text: /Message can't be blank/
    assert_select "p#claim_message_error.field__error", text: /Message can't be blank/
    assert_select "textarea[name='claim[message]'][aria-invalid='true'][aria-describedby='claim_message_error']"
    assert_select "select[name='claim[item_id]'] option[selected][value='#{item.id}']"
    assert_select "textarea[name='claim[message]']"
  end

  test "duplicate claim returns 422 with the validation error" do
    sign_in_as(users(:liam))

    assert_no_difference "Claim.count" do
      post claims_path, params: { claim: { item_id: items(:umbrella).id, message: "Second claim" } }
    end

    assert_response :unprocessable_entity
    assert_select ".form-errors", text: /already submitted a claim for this item/
    assert_select "p#claim_item_id_error.field__error", text: /already submitted a claim for this item/
    assert_select "select[name='claim[item_id]'][aria-invalid='true'][aria-describedby='claim_item_id_error']"
    assert_select "textarea[name='claim[message]']", text: "Second claim"
  end

  test "owner self-claim returns 422 with the error next to the item field" do
    sign_in_as(users(:maya))

    assert_no_difference "Claim.count" do
      post claims_path, params: { claim: { item_id: items(:umbrella).id, message: "This is my umbrella." } }
    end

    assert_response :unprocessable_entity
    assert_select ".form-errors", text: /item owner/
    assert_select "p#claim_item_id_error.field__error", text: /item owner/
    assert_select "select[name='claim[item_id]'][aria-invalid='true'][aria-describedby='claim_item_id_error']"
  end

  test "invalid item id returns 422 with the error next to the item field" do
    sign_in_as(users(:desk))

    assert_no_difference "Claim.count" do
      post claims_path, params: { claim: { item_id: 999_999, message: "Claim for a missing item." } }
    end

    assert_response :unprocessable_entity
    assert_select "p#claim_item_id_error.field__error", text: /Item must exist/
    assert_select "select[name='claim[item_id]'][aria-invalid='true'][aria-describedby='claim_item_id_error']"
  end

  test "claimant can update their message but not the status" do
    sign_in_as(users(:liam))
    claim = claims(:umbrella_sighting)

    patch claim_path(claim), params: { claim: { message: "Updated message", status: "approved" } }

    assert_redirected_to claim_path(claim)
    claim.reload
    assert_equal "Updated message", claim.message
    assert_equal "pending", claim.status
  end

  test "item owner can approve a claim but cannot edit the message" do
    sign_in_as(users(:maya))
    claim = claims(:umbrella_sighting)

    patch claim_path(claim), params: { claim: { status: "approved", message: "Owner edit" } }

    assert_redirected_to claim_path(claim)
    claim.reload
    assert_equal "approved", claim.status
    assert_equal "I saw a similar umbrella at the library front desk.", claim.message
  end

  test "staff can approve a claim" do
    sign_in_as(users(:desk))
    claim = claims(:umbrella_sighting)

    patch claim_path(claim), params: { claim: { status: "rejected" } }

    assert_redirected_to claim_path(claim)
    assert_equal "rejected", claim.reload.status
  end

  test "item owner can approve a claim inline with a Turbo Stream response" do
    sign_in_as(users(:maya))
    claim = claims(:umbrella_sighting)

    patch claim_path(claim),
          params: { claim: { status: "approved" }, stream: "claim_row" },
          headers: { "Accept" => "text/vnd.turbo-stream.html, text/html, application/xhtml+xml" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_select "turbo-stream[action='replace'][target='claim_#{claim.id}']", count: 1
    assert_select "turbo-stream[action='replace'][target='claim_#{claim.id}'] template .status--approved", text: "Approved"
    assert_select "turbo-stream[action='update'][target='flash'] template .flash--notice",
                  text: "Claim was successfully updated."
    assert_equal "approved", claim.reload.status
  end

  test "stream update request without permission is still forbidden" do
    sign_in_as(users(:sam))
    claim = claims(:umbrella_sighting)

    patch claim_path(claim),
          params: { claim: { status: "approved" }, stream: "claim_row" },
          headers: { "Accept" => "text/vnd.turbo-stream.html, text/html" }

    assert_response :forbidden
    assert_equal "pending", claim.reload.status
  end

  test "unrelated student gets 403 for claims they do not own or manage" do
    sign_in_as(users(:sam))
    claim = claims(:umbrella_sighting)

    get edit_claim_path(claim)
    assert_response :forbidden

    patch claim_path(claim), params: { claim: { status: "approved" } }
    assert_response :forbidden

    assert_no_difference "Claim.count" do
      delete claim_path(claim)
    end
    assert_response :forbidden
    assert_equal "pending", claim.reload.status
  end

  test "item owner cannot withdraw a claim" do
    sign_in_as(users(:maya))

    assert_no_difference "Claim.count" do
      delete claim_path(claims(:umbrella_sighting))
    end
    assert_response :forbidden
  end

  test "claimant can withdraw their claim" do
    sign_in_as(users(:liam))

    assert_difference "Claim.count", -1 do
      delete claim_path(claims(:umbrella_sighting))
    end
    assert_redirected_to claims_path
  end

  test "staff can withdraw any claim" do
    sign_in_as(users(:desk))

    assert_difference "Claim.count", -1 do
      delete claim_path(claims(:umbrella_sighting))
    end
    assert_redirected_to claims_path
  end

  test "item page hides the submit-claim link when the item is not open" do
    sign_in_as(users(:desk))

    get item_path(items(:umbrella))
    assert_select "a", text: "Submit a claim", count: 1

    get item_path(items(:id_card))
    assert_select "a", text: "Submit a claim", count: 0
  end

  test "missing claims return 404" do
    sign_in_as(users(:maya))

    get claim_path(999_999)
    assert_response :not_found
    get edit_claim_path(999_999)
    assert_response :not_found
    patch claim_path(999_999), params: { claim: { message: "Nope" } }
    assert_response :not_found
    delete claim_path(999_999)
    assert_response :not_found
  end

  test "claims index preloads claimants and items without N+1 queries" do
    sign_in_as(users(:maya))
    get claims_path
    baseline = count_queries { get claims_path }

    Claim.create!(
      item: items(:umbrella),
      claimant: users(:desk),
      message: "Extra claim for the query count check.",
      status: "pending"
    )

    with_extra_claim = count_queries { get claims_path }
    assert_equal baseline, with_extra_claim
  end

  test "update with only forbidden fields returns 422 instead of a silent success" do
    sign_in_as(users(:liam))
    claim = claims(:umbrella_sighting)

    patch claim_path(claim), params: { claim: { status: "approved" } }

    assert_response :unprocessable_entity
    assert_select ".form-errors", text: /No permitted changes were submitted/
    assert_equal "pending", claim.reload.status
  end

  test "claimant update with a blank message returns 422" do
    sign_in_as(users(:liam))
    claim = claims(:umbrella_sighting)

    patch claim_path(claim), params: { claim: { message: "" } }

    assert_response :unprocessable_entity
    assert_select ".form-errors", text: /Message can't be blank/
    assert_equal "I saw a similar umbrella at the library front desk.", claim.reload.message
  end

  test "owner update with an invalid status returns 422" do
    sign_in_as(users(:maya))
    claim = claims(:umbrella_sighting)

    patch claim_path(claim), params: { claim: { status: "maybe" } }

    assert_response :unprocessable_entity
    assert_select ".form-errors", text: /Status is not included in the list/
    assert_equal "pending", claim.reload.status
  end
end
