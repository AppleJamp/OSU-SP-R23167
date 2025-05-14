class Reminder < ApplicationRecord
  belongs_to :note, inverse_of: :reminders # Přidáno/upraveno inverse_of

  validates :remind_at, presence: true
  validates :description, length: { maximum: 255 }, allow_blank: true
  # Validace `validates :note_id, presence: true` je implicitně pokryta `belongs_to :note` (pokud není `optional: true`)
  # Pokud bys ji tam explicitně měl a chtěl ponechat, je to také v pořádku.

  validate :remind_at_cannot_be_in_the_past

  private

  def remind_at_cannot_be_in_the_past
    if remind_at.present? && remind_at < Time.current
      errors.add(:remind_at, "can't be in the past")
    end
  end
end