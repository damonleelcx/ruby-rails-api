class Session < ApplicationRecord
  belongs_to :user
  
  validates :token, presence: true, uniqueness: true
  validates :expires_at, presence: true
  validates :ip_address, presence: true
  validates :user_agent, presence: true
  
  before_validation :generate_token, on: :create
  before_validation :set_expiration, on: :create
  
  scope :active, -> { where('expires_at > ?', Time.current) }
  scope :expired, -> { where('expires_at <= ?', Time.current) }
  
  def expired?
    expires_at <= Time.current
  end
  
  def active?
    !expired?
  end
  
  def extend_session!
    update!(expires_at: 30.days.from_now)
  end
  
  private
  
  def generate_token
    self.token = SecureRandom.urlsafe_base64(32)
  end
  
  def set_expiration
    self.expires_at = 30.days.from_now
  end
end
