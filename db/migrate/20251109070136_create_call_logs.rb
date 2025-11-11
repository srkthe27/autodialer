class CreateCallLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :call_logs do |t|
      t.references :phone_number, null: false, foreign_key: true
      t.string :status
      t.string :sid
      t.integer :duration
      t.text :message

      t.timestamps
    end
  end
end
