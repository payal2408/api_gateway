class SessionsController < ApplicationController
  def new
  end

  def create
    response = Faraday.post("#{SERVICES[:auth]}/login") do |req|
      req.body = {
        email: params[:email],
        password: params[:password]
      }
    end

    if response.status == 200
      parsed = JSON.parse(response.body) rescue {}
      token = parsed.is_a?(Hash) ? parsed["token"] : nil
      if token
        session[:jwt] = token
        redirect_to songs_path
      else
        flash[:alert] = "Login failed: missing token."
        render :new
      end
    else
      flash[:alert] = "Invalid credentials."
      render :new
    end
  end
end
