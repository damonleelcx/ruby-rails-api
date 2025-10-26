class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :password, presence: true, length: { minimum: 6 }, on: :create
  validates :password_confirmation, presence: true, on: :create
  
  before_save :downcase_email
  before_create :set_defaults
  
  def activate!
    update!(activated: true, activated_at: Time.current)
  end
  
  def deactivate!
    update!(activated: false, activated_at: nil)
  end
  
  def admin?
    admin == true
  end
  
  def activated?
    activated == true
  end
  
  private
  
  def downcase_email
    self.email = email.downcase
  end
  
  def set_defaults
    self.activated ||= false
    self.admin ||= false
  end
end
