class CreateSubscriptions < ActiveRecord::Migration[7.2]
  def change
    create_table :subscriptions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :plan, null: false, default: "basic"
      t.string :status, default: "trial"
      t.decimal :amount, precision: 10, scale: 2
      t.date :start_date
      t.date :end_date
      t.date :trial_end_date
      t.integer :billing_cycle, default: 30

      t.timestamps
    end
  end
end
