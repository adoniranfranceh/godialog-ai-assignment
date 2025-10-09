class CreateChatbots < ActiveRecord::Migration[8.0]
  def change
    create_table :chatbots do |t|
      t.string :name, null: false
      t.text :greeting
      t.jsonb :rules, default: {}
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
