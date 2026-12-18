require "test_helper"

class ItemsIndexTest < ActionDispatch::IntegrationTest
  test "health check returns success" do
    get rails_health_check_path

    assert_response :success
  end

  test "home page lists the seeded items inside the Turbo frame" do
    get root_path

    assert_response :success
    assert_select "turbo-frame#items_results"
    assert_select ".item-card", count: 2
    assert_select ".item-card__title", text: "Black foldable umbrella"
    assert_select ".item-card__title", text: "Student ID card"
  end

  test "keyword search finds matching items" do
    get items_path(q: "umbrella")

    assert_response :success
    assert_select ".item-card", count: 1
    assert_select ".item-card__title", text: "Black foldable umbrella"
  end

  test "keyword search covers title, description, category, and location" do
    {
      "foldable" => "Black foldable umbrella",
      "wooden" => "Black foldable umbrella",
      "Documents" => "Student ID card",
      "table 4" => "Student ID card"
    }.each do |term, title|
      get items_path(q: term)

      assert_response :success
      assert_select ".item-card__title", text: title
    end
  end

  test "treats SQL LIKE wildcards as literal characters" do
    Item.create!(
      user: users(:maya),
      title: "100% cotton towel",
      description: "Promo code A_B with backslash \\ marker",
      kind: "found",
      category: "Accessories",
      location: "Gym",
      occurred_on: Date.new(2026, 12, 18),
      status: "open"
    )

    [ "100%", "A_B", "\\" ].each do |term|
      get items_path(q: term)

      assert_response :success
      assert_select ".item-card__title", text: "100% cotton towel"
    end
  end

  test "renders the Turbo Frame, Stimulus wiring, and clear-filters link" do
    get items_path(q: "umbrella")

    assert_response :success
    assert_select 'turbo-frame#items_results[data-turbo-action="advance"]'
    assert_select 'form.search-form[data-controller="search-form"][data-turbo-frame="items_results"]'
    assert_select 'select[data-action="change->search-form#submit"]', count: 3
    assert_select 'a.button--ghost[data-turbo-frame="items_results"]', text: "Clear filters"
  end

  test "filters by kind, status, and category" do
    get items_path(kind: "found")
    assert_select ".item-card", count: 1
    assert_select ".item-card__title", text: "Student ID card"

    get items_path(status: "claimed")
    assert_select ".item-card", count: 1
    assert_select ".item-card__title", text: "Student ID card"

    get items_path(category: "Accessories")
    assert_select ".item-card", count: 1
    assert_select ".item-card__title", text: "Black foldable umbrella"
  end

  test "ignores unknown filter values" do
    get items_path(kind: "unknown", status: "unknown", category: "Nope")

    assert_response :success
    assert_select ".item-card", count: 2
  end

  test "shows an empty state when nothing matches" do
    get items_path(q: "definitely-not-an-item")

    assert_response :success
    assert_select ".item-card", count: 0
    assert_select ".empty-state"
  end
end
