class Category < ApplicationRecord
  has_many :note_categories, dependent: :destroy
  has_many :notes, through: :note_categories

  validates :name, presence: true,
            uniqueness: { case_sensitive: false },
            length: { minimum: 2, maximum: 50 }

  before_destroy :check_for_notes

  private

  def check_for_notes
    if notes.any?
      errors.add(:base, "Cannot delete category with associated notes.")
      throw(:abort) # This prevents the destroy action from completing
    end
  end
end