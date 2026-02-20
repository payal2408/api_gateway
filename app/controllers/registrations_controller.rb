class RegistrationsController < ApplicationController
  def new
  end

  def create
    response = Faraday.post("#{SERVICES[:auth]}/signup") do |req|
      req.body = {
        name: params[:name],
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
        flash[:alert] = "Signup failed: missing token."
        render :new
      end
    else
      flash[:alert] = "Signup failed."
      render :new
    end
  end
end
