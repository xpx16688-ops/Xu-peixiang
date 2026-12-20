require "test_helper"

class ItemsIndexTest < ActionDispatch::IntegrationTest
  test "health check returns success" do
    get rails_health_check_path

    assert_response :success
  end

  test "home page lists the seeded items inside the Turbo frame" do
    get root_path

    assert_response :success
    assert_select "turbo-frame#items_list"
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
    assert_select 'turbo-frame#items_list[data-turbo-action="advance"]'
    assert_select 'form.search-form[data-controller="search-form"][data-turbo-frame="items_list"]'
    assert_select 'turbo-frame#items_list form.search-form[data-turbo-frame="items_list"]'
    assert_select 'select[data-action="change->search-form#submit"]', count: 4
    assert_select 'a.button--ghost[data-turbo-frame="items_list"]', text: "Clear filters"
    assert_select 'turbo-frame#items_list a[data-turbo-frame="_top"]', count: 1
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

  test "supports newest and oldest sorting" do
    Item.create!(
      user: users(:maya),
      title: "Older extra item",
      description: "Older item for sorting.",
      kind: "lost",
      category: "Books",
      location: "Annex",
      occurred_on: Date.new(2026, 12, 1),
      status: "open",
      created_at: 10.days.ago,
      updated_at: 10.days.ago
    )
    Item.create!(
      user: users(:maya),
      title: "Newer extra item",
      description: "Newer item for sorting.",
      kind: "found",
      category: "Books",
      location: "Annex",
      occurred_on: Date.new(2026, 12, 2),
      status: "open",
      created_at: 10.days.from_now,
      updated_at: 10.days.from_now
    )

    get items_path(sort: "oldest")
    titles = css_select(".item-card__title").map { |element| element.text.strip }
    assert_equal "Older extra item", titles.first

    get items_path(sort: "newest")
    titles = css_select(".item-card__title").map { |element| element.text.strip }
    assert_equal "Newer extra item", titles.first

    get items_path(sort: "not-a-real-sort")
    assert_response :success
  end

  test "paginates with per_page and page" do
    get items_path(per_page: 1, page: 1)
    assert_select ".item-card", count: 1
    assert_select ".pagination"

    get items_path(per_page: 1, page: 2)
    assert_select ".item-card", count: 1

    get items_path(per_page: 999)
    assert_select ".item-card", count: 2

    get items_path(page: 0)
    assert_response :success
    assert_select ".item-card", count: 2
  end

  test "returns a matching items_list Turbo Frame for a frame request" do
    get items_path(kind: "lost"), headers: { "Turbo-Frame" => "items_list" }

    assert_response :success
    assert_select "turbo-frame#items_list"
    assert_select ".item-card", count: 1
  end

  test "items index preloads users and claims without N+1 queries" do
    get items_path
    baseline = count_queries { get items_path }

    3.times do |index|
      Item.create!(
        user: users(:maya),
        title: "Extra query-count item #{index}",
        description: "Extra item for query counting.",
        kind: "lost",
        category: "Books",
        location: "Annex",
        occurred_on: Date.new(2026, 12, 20),
        status: "open"
      )
    end

    with_extra_items = count_queries { get items_path }
    assert_equal baseline, with_extra_items
  end

  test "handles huge or array pagination parameters and array keyword safely" do
    get items_path(page: "99999999999999999999999999")
    assert_response :success

    get items_path(per_page: "999999999999")
    assert_response :success

    get "/items?page[]=1&per_page[]=2&q[]=umbrella"
    assert_response :success
    assert_select ".item-card", count: 2
  end
end
