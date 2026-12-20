require "test_helper"

class ItemsCrudTest < ActionDispatch::IntegrationTest
  test "guests can view the item index and a single item" do
    get items_path
    assert_response :success

    get item_path(items(:umbrella))
    assert_response :success
    assert_select "h1", text: "Black foldable umbrella"
    assert_select ".empty-state", text: /Log in to view and submit claims/
  end

  test "guests are redirected to login for item mutations" do
    get new_item_path
    assert_redirected_to login_path

    get edit_item_path(items(:umbrella))
    assert_redirected_to login_path

    assert_no_difference "Item.count" do
      post items_path, params: { item: valid_item_params }
    end
    assert_redirected_to login_path

    patch item_path(items(:umbrella)), params: { item: { title: "Hijacked" } }
    assert_redirected_to login_path

    delete item_path(items(:umbrella))
    assert_redirected_to login_path
  end

  test "signed in user can open the new item form" do
    sign_in_as(users(:maya))
    get new_item_path

    assert_response :success
    assert_select "form[action='#{items_path}']"
    assert_select "input[name='item[title]']"
    assert_select "input[name='item[occurred_on]']"
    assert_select "select[name='item[kind]']"
    assert_select "textarea[name='item[description]']"
  end

  test "signed in user can create an item owned by themselves" do
    sign_in_as(users(:liam))

    assert_difference "Item.count", 1 do
      post items_path, params: { item: valid_item_params(title: "Lost headphones") }
    end

    created = Item.order(:id).last
    assert_redirected_to item_path(created)
    assert_equal users(:liam), created.user
    assert_equal "open", created.status
    follow_redirect!
    assert_select "h1", text: "Lost headphones"
    assert_select ".flash--notice", text: /successfully created/i
  end

  test "create ignores a spoofed owner or status" do
    sign_in_as(users(:liam))
    post items_path, params: {
      item: valid_item_params(title: "Spoofed item").merge(
        user_id: users(:maya).id,
        status: "resolved"
      )
    }

    created = Item.order(:id).last
    assert_equal users(:liam), created.user
    assert_equal "open", created.status
  end

  test "invalid create re-renders the form with 422, errors, and retained values" do
    sign_in_as(users(:maya))

    assert_no_difference "Item.count" do
      post items_path, params: { item: valid_item_params(title: "", category: "Kept category") }
    end

    assert_response :unprocessable_entity
    assert_select ".form-errors", text: /Title can't be blank/
    assert_select "p#item_title_error.field__error", text: /Title can't be blank/
    assert_select "input[name='item[title]'][aria-invalid='true'][aria-describedby='item_title_error']"
    assert_select "input[name='item[category]'][value='Kept category']"
  end

  test "owner can edit and update their item" do
    sign_in_as(users(:maya))
    item = items(:umbrella)

    get edit_item_path(item)
    assert_response :success
    assert_select "input[name='item[title]'][value='Black foldable umbrella']"

    patch item_path(item), params: { item: { title: "Updated umbrella", status: "resolved" } }

    assert_redirected_to item_path(item)
    item.reload
    assert_equal "Updated umbrella", item.title
    assert_equal "resolved", item.status
    follow_redirect!
    assert_select ".flash--notice", text: /successfully updated/i
  end

  test "invalid update re-renders the form with 422 and retained values" do
    sign_in_as(users(:maya))
    item = items(:umbrella)

    patch item_path(item), params: { item: { title: "", description: "Keep this description" } }

    assert_response :unprocessable_entity
    assert_select ".form-errors", text: /Title can't be blank/
    assert_select "p#item_title_error.field__error", text: /Title can't be blank/
    assert_select "input[name='item[title]'][aria-invalid='true']"
    assert_select "textarea[name='item[description]']", text: "Keep this description"
    assert_equal "Black foldable umbrella", item.reload.title
  end

  test "a non-owner student gets 403 for edit, update, and destroy" do
    sign_in_as(users(:sam))
    item = items(:umbrella)

    get edit_item_path(item)
    assert_response :forbidden

    patch item_path(item), params: { item: { title: "Hijacked" } }
    assert_response :forbidden

    assert_no_difference "Item.count" do
      delete item_path(item)
    end
    assert_response :forbidden
    assert_equal "Black foldable umbrella", item.reload.title
  end

  test "staff can update and delete any item" do
    sign_in_as(users(:desk))
    item = items(:umbrella)

    patch item_path(item), params: { item: { status: "claimed" } }
    assert_redirected_to item_path(item)
    assert_equal "claimed", item.reload.status

    assert_difference "Item.count", -1 do
      delete item_path(item)
    end
    assert_redirected_to items_path
  end

  test "missing items return 404" do
    get item_path(999_999)
    assert_response :not_found

    sign_in_as(users(:maya))
    get edit_item_path(999_999)
    assert_response :not_found

    patch item_path(999_999), params: { item: { title: "Nope" } }
    assert_response :not_found

    delete item_path(999_999)
    assert_response :not_found
  end

  private

  def valid_item_params(title: "Lost headphones", category: "Electronics")
    {
      title: title,
      description: "Black over-ear headphones in a grey case.",
      kind: "lost",
      category: category,
      location: "Main Library",
      occurred_on: "2026-12-20"
    }
  end
end
