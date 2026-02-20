class RegistrationsController < ApplicationController
  def new
  end

  def create
    response = HTTParty.post(
      "http://localhost:3001/signup",
      body: {
        name: params[:name],
        email: params[:email],
        password: params[:password]
      }
    )

    if response.code == 200
      parsed = response.parsed_response
      token = parsed.is_a?(Hash) ? parsed["token"] : nil
      token ||= response["token"] if response.respond_to?(:[])
      token ||= begin
        JSON.parse(response.body)["token"]
      rescue
        nil
      end
      if token.present?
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
