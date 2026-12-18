class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description, null: false
      t.string :kind, null: false, default: "lost"
      t.string :category, null: false
      t.string :location, null: false
      t.date :occurred_on, null: false
      t.string :status, null: false, default: "open"

      t.timestamps
    end

    add_index :items, :category
    add_index :items, [ :kind, :status ]
    add_check_constraint :items, "kind IN ('lost', 'found')", name: "items_kind_check"
    add_check_constraint :items, "status IN ('open', 'claimed', 'resolved')", name: "items_status_check"
  end
end
