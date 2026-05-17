class CreateQuestions < ActiveRecord::Migration[7.2]
  def change
    create_table :questions do |t|
      t.string :title
      t.text :bad_code
      t.string :violated_principle
      t.text :explanation
      t.string :chapter_ref

      t.timestamps
    end
  end
end
