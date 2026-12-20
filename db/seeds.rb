# Repeatable demo data for CampusFound.
#
# Run with `bin/rails db:seed` (or automatically via `bin/rails db:setup`).
# Every record is found-or-initialized by a stable business key, so running
# the seeds again updates the demo data instead of creating duplicates.

ActiveRecord::Base.transaction do
  user_attributes = {
    maya: { name: "Maya Chen", email: "maya@example.edu", role: "student", password: "password123", password_confirmation: "password123" },
    liam: { name: "Liam Patel", email: "liam@example.edu", role: "student", password: "password123", password_confirmation: "password123" },
    desk: { name: "Campus Lost & Found Desk", email: "lost-found@example.edu", role: "staff", password: "password123", password_confirmation: "password123" }
  }

  users = user_attributes.to_h do |key, attributes|
    user = User.find_or_initialize_by(email: attributes[:email])
    user.update!(attributes)
    [ key, user ]
  end

  item_attributes = [
    {
      key: :umbrella,
      user: users[:maya],
      title: "Black foldable umbrella",
      description: "Compact black umbrella with a wooden handle; likely left near the library entrance.",
      kind: "lost",
      category: "Accessories",
      location: "Main Library entrance",
      occurred_on: Date.new(2026, 12, 15),
      status: "open"
    },
    {
      key: :id_card,
      user: users[:liam],
      title: "Student ID card",
      description: "Found on a table; the name on the card starts with the letter M.",
      kind: "found",
      category: "Documents",
      location: "Cafeteria, table 4",
      occurred_on: Date.new(2026, 12, 16),
      status: "claimed"
    },
    {
      key: :bottle,
      user: users[:desk],
      title: "Blue reusable water bottle",
      description: "Blue metal bottle with a red sticker and two initials on the base.",
      kind: "found",
      category: "Accessories",
      location: "Sports Center locker area",
      occurred_on: Date.new(2026, 12, 17),
      status: "open"
    },
    {
      key: :textbook,
      user: users[:liam],
      title: "Calculus textbook",
      description: "A worn calculus textbook left in Room B204; returned to the front desk.",
      kind: "lost",
      category: "Books",
      location: "Room B204",
      occurred_on: Date.new(2026, 12, 17),
      status: "resolved"
    }
  ]

  items = item_attributes.to_h do |attributes|
    owner = attributes.fetch(:user)
    item = Item.find_or_initialize_by(user: owner, title: attributes[:title])
    item.assign_attributes(attributes.except(:key, :user))
    item.save!
    [ attributes[:key], item ]
  end

  claim_attributes = [
    {
      item: items[:umbrella],
      claimant: users[:liam],
      message: "I saw a similar umbrella at the library front desk.",
      status: "pending"
    },
    {
      item: items[:id_card],
      claimant: users[:maya],
      message: "That ID card has my name on it.",
      status: "approved"
    },
    {
      item: items[:bottle],
      claimant: users[:maya],
      message: "Mine - it has a red sticker with my initials.",
      status: "pending"
    },
    {
      item: items[:textbook],
      claimant: users[:maya],
      message: "I found this textbook in Room B204 and returned it to the front desk.",
      status: "approved"
    }
  ]

  claim_attributes.each do |attributes|
    claim = Claim.find_or_initialize_by(item: attributes[:item], claimant: attributes[:claimant])
    claim.update!(message: attributes[:message], status: attributes[:status])
  end

  puts "Seeded #{User.count} users, #{Item.count} items, and #{Claim.count} claims."
end
