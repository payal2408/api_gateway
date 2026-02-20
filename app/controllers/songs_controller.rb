class SongsController < ApplicationController
  before_action :require_login

  def index
    log_token_state("index")
    @token_present = session[:jwt].present?
    @media_type = params[:media_type]
    
    query_params = @media_type.present? ? "?media_type=#{@media_type}" : ""
    response = Faraday.get("#{SERVICES[:music]}/songs#{query_params}") do |req|
      req.headers["Authorization"] = "Bearer #{session[:jwt].to_s.strip}"
    end

    if response.status.between?(200, 299)
      parsed = JSON.parse(response.body)
      @songs = if parsed.is_a?(Hash)
        parsed["songs"] || []
      else
        parsed || []
      end
    else
      parsed = JSON.parse(response.body) rescue {}
      @error = parsed.is_a?(Hash) ? parsed["error"] : "Unable to load songs"
      @songs = []
    end
  end

  def new
  end

  def create
    log_token_state("create")
    
    body = {
      title: params[:title],
      artist: params[:artist],
      media_type: params[:media_type],
      genre: params[:genre]
    }
    
    # Add file if present
    if params[:file].present?
      body[:file] = params[:file]
    end
    
    response = Faraday.post("#{SERVICES[:music]}/songs") do |req|
      req.headers["Authorization"] = "Bearer #{session[:jwt].to_s.strip}"
      req.body = body
    end

    if response.status.between?(200, 299)
      flash[:notice] = "#{params[:media_type].capitalize} created."
      redirect_to songs_path
    else
      parsed = JSON.parse(response.body) rescue {}
      @error = parsed.is_a?(Hash) ? parsed["error"] : "Unable to create #{params[:media_type]}"
      @error = "Please log in first." if response.status == 401
      render :new
    end
  end

  private
  def log_token_state(action_name)
    token = session[:jwt].to_s
    Rails.logger.info("SongsController##{action_name} token_present=#{token.present?} token_length=#{token.length}")
  end

  def require_login
    return if session[:jwt].present?

    flash[:alert] = "Please log in first."
    redirect_to login_path
  end
end
