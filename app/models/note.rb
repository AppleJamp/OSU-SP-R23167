class Note < ApplicationRecord
  belongs_to :user

  has_many :note_categories, dependent: :destroy
  has_many :categories, through: :note_categories

  has_many :note_tags, dependent: :destroy
  has_many :tags, through: :note_tags

  has_many :reminders, dependent: :destroy, inverse_of: :note # Přidáno/upraveno inverse_of

  has_rich_text :content
  has_many_attached :attachments

  accepts_nested_attributes_for :reminders,
                                allow_destroy: true,
                                reject_if: :all_blank

  FORBIDDEN_WORDS = %w[hrůza děs běs spam]

  validates :title, presence: true, length: { minimum: 3, maximum: 250 }
  validates :content, presence: true
  validates :user_id, presence: true
  validates :priority, numericality: {
    only_integer: true,
    greater_than_or_equal_to: 1,
    less_than_or_equal_to: 5,
    allow_nil: true
  }

  validate :title_does_not_contain_forbidden_words

  after_create :log_note_creation
  after_create :send_creation_notification

  private

  def title_does_not_contain_forbidden_words
    return if title.blank?

    FORBIDDEN_WORDS.each do |word|
      if title.downcase.include?(word.downcase)
        errors.add(:title, "obsahuje nevhodné slovo: '#{word}'")
        break
      end
    end
  end

  def log_note_creation
    Rails.logger.info "Note created with ID: #{id}, Title: '#{title}' by User ID: #{user_id} at #{created_at}"
  end

  def send_creation_notification
    NoteMailer.notify_author_on_creation(self).deliver_later
  end
end