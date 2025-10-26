class Api::UsersController < ApplicationController
  before_action :authenticate_user, only: [:logout, :profile]
  before_action :set_user, only: [:reset_password]
  
  # POST /api/signup
  def signup
    @user = User.new(user_params)
    
    if @user.save
      @user.activate! # Auto-activate user
      session = create_session(@user)
      
      render json: {
        success: true,
        message: 'User registration successful',
        data: {
          user: user_response(@user),
          session: session_response(session)
        }
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Registration failed',
        errors: @user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end
  
  # POST /api/signin
  def signin
    @user = User.find_by(email: params[:email]&.downcase)
    
    if @user&.authenticate(params[:password])
      unless @user.activated?
        return render json: {
          success: false,
          message: 'Account not activated'
        }, status: :forbidden
      end
      
      session = create_session(@user)
      
      render json: {
        success: true,
        message: 'Login successful',
        data: {
          user: user_response(@user),
          session: session_response(session)
        }
      }
    else
      render json: {
        success: false,
        message: 'Invalid email or password'
      }, status: :unauthorized
    end
  end
  
  # DELETE /api/logout
  def logout
    @current_session&.destroy
    
    render json: {
      success: true,
      message: 'Logout successful'
    }
  end
  
  # POST /api/forget_password
  def forget_password
    @user = User.find_by(email: params[:email]&.downcase)
    
    if @user
      # Here should send password reset email
      # For demo purposes, we generate a reset token and store it
      reset_token = SecureRandom.urlsafe_base64(32)
      Rails.cache.write("password_reset_#{reset_token}", @user.id, expires_in: 1.hour)
      
      render json: {
        success: true,
        message: 'Password reset email sent',
        data: {
          reset_token: reset_token # In production, token should not be returned
        }
      }
    else
      render json: {
        success: false,
        message: 'Email does not exist'
      }, status: :not_found
    end
  end
  
  # POST /api/reset_password
  def reset_password
    reset_token = params[:reset_token]
    user_id = Rails.cache.read("password_reset_#{reset_token}")
    
    unless user_id
      return render json: {
        success: false,
        message: 'Invalid or expired reset token'
      }, status: :bad_request
    end
    
    @user = User.find(user_id)
    
    if @user.update(password: params[:password], password_confirmation: params[:password_confirmation])
      Rails.cache.delete("password_reset_#{reset_token}")
      
      # Clear all existing sessions
      @user.sessions.destroy_all
      
      render json: {
        success: true,
        message: 'Password reset successful'
      }
    else
      render json: {
        success: false,
        message: 'Password reset failed',
        errors: @user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end
  
  # GET /api/profile
  def profile
    render json: {
      success: true,
      data: {
        user: user_response(@current_user)
      }
    }
  end
  
  private
  
  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end
  
  def create_session(user)
    user.sessions.create!(
      ip_address: request.remote_ip,
      user_agent: request.user_agent
    )
  end
  
  def authenticate_user
    token = request.headers['Authorization']&.split(' ')&.last
    
    unless token
      return render json: {
        success: false,
        message: 'Missing authentication token'
      }, status: :unauthorized
    end
    
    @current_session = Session.active.find_by(token: token)
    
    unless @current_session
      return render json: {
        success: false,
        message: 'Invalid or expired token'
      }, status: :unauthorized
    end
    
    @current_user = @current_session.user
  end
  
  def set_user
    # This method is used in reset_password, but actual user is obtained through token
  end
  
  def user_response(user)
    {
      id: user.id,
      name: user.name,
      email: user.email,
      activated: user.activated?,
      admin: user.admin?,
      created_at: user.created_at,
      updated_at: user.updated_at
    }
  end
  
  def session_response(session)
    {
      token: session.token,
      expires_at: session.expires_at
    }
  end
end
