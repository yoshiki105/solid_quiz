class AddGoodCodeToQuestions < ActiveRecord::Migration[7.2]
  def change
    add_column :questions, :good_code, :text
  end
end
