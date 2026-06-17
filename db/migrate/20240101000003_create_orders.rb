class CreateOrders < ActiveRecord::Migration[7.2]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.references :subscription, null: false, foreign_key: true
      t.string :status, default: "pending"
      t.decimal :total, precision: 10, scale: 2
      t.string :payment_ref

      t.timestamps
    end
  end
end
