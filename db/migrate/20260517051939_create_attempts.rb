class CreateAttempts < ActiveRecord::Migration[7.2]
  def change
    create_table :attempts do |t|
      t.references :quiz_session, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true
      t.string :selected_principle
      t.boolean :is_correct
      t.integer :order_index

      t.timestamps
    end
  end
end
