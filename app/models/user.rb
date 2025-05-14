class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :notes, dependent: :destroy

  attr_accessor :terms_accepted

  enum :role, { user: 0, admin: 1 } # Definice rolí

  validates :name, presence: { message: "prosím vyplňte, je povinné." }
  validates :terms_accepted, acceptance: true

  after_initialize :set_default_role, if: :new_record? # Nastavení výchozí role

  before_save :downcase_email

  private

  def set_default_role
    self.role ||= :user
  end

  def downcase_email
    self.email = email.downcase if email.present? && email_changed?
  end
end