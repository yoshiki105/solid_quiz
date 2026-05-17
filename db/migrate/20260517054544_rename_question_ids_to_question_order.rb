class RenameQuestionIdsToQuestionOrder < ActiveRecord::Migration[7.2]
  def change
    rename_column :quiz_sessions, :question_ids, :question_order
  end
end
