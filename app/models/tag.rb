class Tag < ApplicationRecord
  has_many :note_tags, dependent: :destroy
  has_many :notes, through: :note_tags

  validates :name, presence: true,
            uniqueness: { case_sensitive: false },
            length: { minimum: 2, maximum: 50 }
end