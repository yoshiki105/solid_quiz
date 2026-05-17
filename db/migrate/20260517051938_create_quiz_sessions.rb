class CreateQuizSessions < ActiveRecord::Migration[7.2]
  def change
    create_table :quiz_sessions do |t|
      t.integer :score, default: 0, null: false
      t.integer :total_questions, default: 10, null: false
      t.integer :current_streak, default: 0, null: false
      t.integer :best_streak, default: 0, null: false
      t.boolean :ordered, default: false, null: false
      t.datetime :completed_at

      t.timestamps
    end
  end
end
