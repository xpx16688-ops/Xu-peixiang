require "application_system_test_case"

class CampusFoundFlowTest < ApplicationSystemTestCase
  test "guest filters items in the list frame and clears filters" do
    visit root_path

    assert_selector ".item-card", count: 2

    select "Found", from: "kind"
    assert_selector ".item-card", count: 1
    assert_selector ".item-card .badge--found"
    assert_selector "#kind:focus"

    click_link "Clear filters"
    assert_selector ".item-card", count: 2
    assert_field "Keyword", with: ""
    assert_selector "#items_results_heading:focus"

    select "Oldest first", from: "Sort"
    assert_selector "#sort:focus"
    assert_includes page.current_url, "sort=oldest"
  end

  test "pagination links update the item frame without reloading the page" do
    visit items_path(per_page: 1)
    assert_selector ".item-card", count: 1
    page.execute_script("window.__task7PaginationMarker = 'still-here'")

    within("turbo-frame#items_list") do
      find("a[rel='next']", match: :first).click
    end

    assert_selector ".item-card", count: 1
    assert_includes page.current_url, "page=2"
    assert_equal "still-here", evaluate_script("window.__task7PaginationMarker")
  end

  test "member creates, edits, and deletes an item with confirmation" do
    sign_in_as "maya@example.edu"

    click_link "Post an item"
    assert_current_path new_item_path

    click_button "Create item"
    assert_selector "p.field__error[data-client-error-for='item_title']", text: "This field is required."
    assert_current_path new_item_path

    fill_in "Title", with: "Task 7 demo backpack"
    assert_no_selector "p.field__error[data-client-error-for='item_title']"
    select "Found", from: "Type"
    fill_in "Category", with: "Bags"
    fill_in "Location", with: "Science Hall"
    fill_in "Description", with: "Blue backpack with a laptop sleeve."
    page.execute_script("window.__task7DriveMarker = 'same-document'")
    click_button "Create item"

    assert_text "Item was successfully created."
    assert_text "Task 7 demo backpack"
    item = Item.find_by!(title: "Task 7 demo backpack")
    assert_equal "same-document", evaluate_script("window.__task7DriveMarker")

    click_link "Edit"
    fill_in "Title", with: "Task 7 demo backpack (updated)"
    click_button "Save changes"

    assert_text "Item was successfully updated."
    assert_text "Task 7 demo backpack (updated)"
    assert_equal "same-document", evaluate_script("window.__task7DriveMarker")

    accept_confirm do
      click_button "Delete"
    end
    assert_current_path items_path
    assert_text "Item was successfully deleted."
    assert_no_text "Task 7 demo backpack (updated)"
    assert_nil Item.find_by(id: item.id)
    assert_equal "same-document", evaluate_script("window.__task7DriveMarker")
    assert_selector "turbo-frame#items_list"
    select "Found", from: "kind"
    assert_selector ".item-card", count: 1
  end

  test "server validation errors appear next to their fields" do
    sign_in_as "maya@example.edu"
    item = items(:umbrella)
    visit edit_item_path(item)

    page.execute_script("document.querySelector('#item_title').removeAttribute('required')")
    fill_in "Title", with: ""
    click_button "Save changes"

    assert_selector "p#item_title_error.field__error", text: "Title can't be blank"
    assert_selector "input#item_title[aria-invalid='true']"
    assert_field "Location", with: item.location
  end

  test "claimant submits a claim and owner approves it inline" do
    sign_in_as "sam@example.edu"
    item = items(:umbrella)
    visit item_path(item)

    click_link "Submit a claim"
    fill_in "Message", with: "I left it at the library help desk."
    click_button "Submit claim"

    assert_text "Claim was successfully submitted."
    claim = Claim.find_by!(message: "I left it at the library help desk.")
    assert_current_path claim_path(claim)

    click_button "Log out"
    assert_text "Signed out."
    sign_in_as "maya@example.edu"
    visit item_path(item)
    page.execute_script("window.__task7Marker = 'still-here'")

    within("#claim_#{claim.id}") do
      click_button "Approve"
    end

    assert_selector "#claim_#{claim.id} .status--approved", text: /approved/i
    assert_text "Claim was successfully updated."
    assert_equal "still-here", evaluate_script("window.__task7Marker")
    assert_equal "approved", claim.reload.status
  end

  test "claimant can edit and withdraw a claim with confirmation" do
    sign_in_as "liam@example.edu"
    claim = claims(:umbrella_sighting)
    visit claim_path(claim)

    click_link "Edit"
    fill_in "Message", with: "Updated claim message."
    click_button "Save changes"

    assert_text "Claim was successfully updated."
    assert_text "Updated claim message."

    accept_confirm do
      click_button "Withdraw"
    end
    assert_current_path claims_path
    assert_text "Claim was successfully withdrawn."
    assert_nil Claim.find_by(id: claim.id)
  end

  test "failed frame request shows a readable error and can be retried" do
    visit root_path
    assert_selector ".item-card", count: 2
    page.execute_script <<~JS
      window.__originalFetch = window.fetch;
      window.fetch = function(input, init) {
        const url = typeof input === "string" ? input : input.url;
        if (url.includes("/items") && !window.__task7FailedOnce) {
          window.__task7FailedOnce = true;
          return Promise.reject(new TypeError("Simulated network failure"));
        }
        return window.__originalFetch(input, init);
      };
    JS

    select "Found", from: "kind"

    assert_selector ".request-error:not([hidden])", text: /could not reach the server/i
    click_button "Retry"

    assert_selector ".item-card", count: 1
    assert_no_selector ".request-error:not([hidden])"
  end

  test "submit button is disabled while a request is in flight" do
    sign_in_as "maya@example.edu"
    visit new_item_path
    fill_in "Title", with: "In-flight submit item"
    select "Found", from: "Type"
    fill_in "Category", with: "Bags"
    fill_in "Location", with: "Science Hall"
    fill_in "Description", with: "Created while checking the submit state."
    page.execute_script <<~JS
      window.__originalFetch = window.fetch;
      window.fetch = async function(input, init) {
        const method = (init && init.method) || (input instanceof Request ? input.method : "GET");
        if (method.toUpperCase() === "POST") {
          await new Promise((resolve) => setTimeout(resolve, 700));
        }
        return window.__originalFetch(input, init);
      };
    JS

    click_button "Create item"

    assert_button "Saving…", disabled: true
    assert_text "Item was successfully created."
  end

  test "list frame exposes a loading state while refreshing" do
    visit root_path
    page.execute_script <<~JS
      window.__originalFetch = window.fetch;
      window.fetch = async function(input, init) {
        const url = typeof input === "string" ? input : input.url;
        if (url.includes("/items")) {
          await new Promise((resolve) => setTimeout(resolve, 800));
        }
        return window.__originalFetch(input, init);
      };
    JS

    select "Found", from: "kind"

    assert_selector "turbo-frame#items_list[aria-busy='true']"
    assert_selector "turbo-frame#items_list .frame-loading", text: "Updating items…", visible: :visible
    assert_selector ".item-card", count: 1
  end

  test "normal browser flows produce no console errors or warnings" do
    browser_logs
    visit root_path
    select "Found", from: "kind"
    assert_selector ".item-card", count: 1
    visit item_path(items(:umbrella))
    assert_text "Black foldable umbrella"

    sign_in_as "maya@example.edu"
    visit items_path
    assert_selector "turbo-frame#items_list"
    click_link "Post an item"
    assert_current_path new_item_path
    visit claims_path
    assert_selector "turbo-frame#claims_list"
    click_button "Log out"
    assert_text "Signed out."

    serious_logs = browser_logs.select { |entry| %w[SEVERE WARNING].include?(entry.level) }
    messages = serious_logs.map { |entry| "#{entry.level}: #{entry.message}" }
    assert_empty serious_logs, messages.join("\n")
  end

  private

  def browser_logs
    page.driver.browser.logs.get(:browser)
  end

  def sign_in_as(email)
    visit login_path
    fill_in "Email", with: email
    fill_in "Password", with: "password123"
    click_button "Log in"
    assert_text "Signed in successfully."
  end
end
