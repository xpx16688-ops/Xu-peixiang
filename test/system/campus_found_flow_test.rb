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
    assert_selector "#items_results_heading:focus"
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
    wait_for_turbo_idle

    click_link "Edit"
    fill_in "Title", with: "Task 7 demo backpack (updated)"
    click_button "Save changes"

    assert_text "Item was successfully updated."
    assert_text "Task 7 demo backpack (updated)"
    assert_equal "same-document", evaluate_script("window.__task7DriveMarker")
    wait_for_turbo_idle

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

  test "claimant submits a claim" do
    sign_in_as "sam@example.edu"
    item = items(:umbrella)

    visit new_claim_path(item_id: item.id)
    assert_selector "h1", text: "Submit a claim"
    set_claim_message("I left it at the library help desk.")
    page.execute_script("document.querySelector('#claim_message').form.querySelector('input[type=submit]').click()")

    assert_text "Claim was successfully submitted."
    claim = Claim.find_by!(message: "I left it at the library help desk.")
    assert_current_path claim_path(claim)
    wait_for_turbo_idle
    assert_text "I left it at the library help desk."
    assert_text "Sam Rivera"
  end

  test "item owner approves a claim inline" do
    sign_in_as "maya@example.edu"
    item = items(:umbrella)
    claim = claims(:umbrella_sighting)
    visit item_path(item)
    page.execute_script("window.__task7Marker = 'still-here'")

    within("#claim_#{claim.id}") do
      click_button "Approve"
    end

    assert_selector "#claim_#{claim.id} .status--approved", text: /approved/i
    assert_text "Claim was successfully updated."
    assert_equal "still-here", evaluate_script("window.__task7Marker")
    assert_equal "approved", claim.reload.status
    assert_selector "#claim_#{claim.id} [data-stream-focus-fallback]:focus"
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
    wait_for_turbo_idle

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
    assert_no_selector "#items_search_submit[disabled]"
    click_button "Retry"

    assert_selector ".item-card", count: 1
    assert_no_selector ".request-error:not([hidden])"
    assert_selector "#items_results_heading:focus"
  end

  test "full-page server error keeps the form and allows retry" do
    sign_in_as "maya@example.edu"
    visit new_item_path
    fill_in "Title", with: "Server 500 recovery item"
    select "Found", from: "Type"
    fill_in "Category", with: "Bags"
    fill_in "Location", with: "Science Hall"
    fill_in "Description", with: "This form must survive a server error."
    page.execute_script <<~JS
      window.__originalFetch = window.fetch;
      window.fetch = function(input, init) {
        const method = (init && init.method) || (input instanceof Request ? input.method : "GET");
        if (method.toUpperCase() === "POST" && !window.__task7Failed500) {
          window.__task7Failed500 = true;
          return Promise.resolve(new Response(
            "<html><body>Server error probe</body></html>",
            { status: 500, headers: { "Content-Type": "text/html" } }
          ));
        }
        return window.__originalFetch(input, init);
      };
    JS

    click_button "Create item"

    assert_selector ".request-error:not([hidden])", text: /server could not complete/i
    assert_current_path new_item_path
    assert_text "Post a lost or found item"
    assert_no_text "Server error probe"
    assert_button "Create item", disabled: false

    click_button "Retry"
    assert_text "Item was successfully created."
    assert_text "Server 500 recovery item"
  end

  test "failed full-page link navigation can retry into the destination" do
    visit root_path
    title = find(".item-card__title a", match: :first).text
    page.execute_script <<~JS
      window.__originalFetch = window.fetch;
      window.fetch = function(input, init) {
        const url = typeof input === "string" ? input : input.url;
        const method = (init && init.method) || (input instanceof Request ? input.method : "GET");
        if (method.toUpperCase() === "GET" && /\\/items\\/\\d+$/.test(url) && !window.__task7FailedLinkOnce) {
          window.__task7FailedLinkOnce = true;
          return Promise.reject(new TypeError("Simulated link navigation failure"));
        }
        return window.__originalFetch(input, init);
      };
    JS

    find(".item-card__title a", match: :first).click
    assert_selector ".request-error:not([hidden])", text: /could not reach the server/i
    assert_current_path root_path

    click_button "Retry"
    assert_selector "h1", text: title
    assert_current_path item_path(Item.find_by!(title: title))
  end

  test "full-page link server error keeps the page and allows retry" do
    visit root_path
    title = find(".item-card__title a", match: :first).text
    page.execute_script <<~JS
      window.__originalFetch = window.fetch;
      window.fetch = function(input, init) {
        const url = typeof input === "string" ? input : input.url;
        const method = (init && init.method) || (input instanceof Request ? input.method : "GET");
        if (method.toUpperCase() === "GET" && /\\/items\\/\\d+$/.test(url) && !window.__task7FailedLink500) {
          window.__task7FailedLink500 = true;
          return Promise.resolve(new Response(
            "<html><body>Link error probe</body></html>",
            { status: 500, headers: { "Content-Type": "text/html" } }
          ));
        }
        return window.__originalFetch(input, init);
      };
    JS

    find(".item-card__title a", match: :first).click

    assert_selector ".request-error:not([hidden])", text: /server could not complete/i
    assert_current_path root_path
    assert_text "Help every lost item find its way home."
    assert_no_text "Link error probe"

    click_button "Retry"
    assert_selector "h1", text: title
    assert_current_path item_path(Item.find_by!(title: title))
  end

  test "duplicate claim shows the server error next to the item select" do
    sign_in_as "liam@example.edu"
    item = items(:umbrella)
    visit new_claim_path(item_id: item.id)
    fill_in "Message", with: "This duplicates my existing claim."

    click_button "Submit claim"

    assert_selector "p#claim_item_id_error.field__error", text: /already submitted a claim for this item/i
    assert_selector "select#claim_item_id[aria-invalid='true']"
    assert_current_path new_claim_path(item_id: item.id)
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
    wait_for_turbo_idle
    visit claims_path
    assert_selector "turbo-frame#claims_list"
    log_out

    serious_logs = browser_logs.select { |entry| %w[SEVERE WARNING].include?(entry.level) }
    messages = serious_logs.map { |entry| "#{entry.level}: #{entry.message}" }
    assert_empty serious_logs, messages.join("\n")
  end

  private

  def browser_logs
    page.driver.browser.logs.get(:browser)
  end

  def set_claim_message(message)
    page.execute_script <<~JS, message
      const field = document.querySelector("#claim_message")
      field.focus()
      field.value = arguments[0]
      field.dispatchEvent(new Event("input", { bubbles: true }))
      field.dispatchEvent(new Event("change", { bubbles: true }))
    JS
    assert_field "Message", with: message
  end

  def log_out
    page.execute_script <<~JS
      const button = document.querySelector('form[action$="/logout"] button, form[action$="/logout"] input[type="submit"]')
      button.click()
    JS
    assert_text "Signed out."
    wait_for_turbo_idle
  end

  def wait_for_turbo_idle
    deadline = Time.now + Capybara.default_max_wait_time
    while evaluate_script("document.documentElement.getAttribute('aria-busy') === 'true'")
      raise "Turbo navigation did not become idle" if Time.now > deadline

      sleep 0.05
    end
    sleep 0.2
  end

  def sign_in_as(email)
    visit login_path
    fill_in "Email", with: email
    fill_in "Password", with: "password123"
    click_button "Log in"
    assert_text "Signed in successfully."
    wait_for_turbo_idle
  end
end
