class PlaylistsController < ApplicationController
  before_action :require_login

  def index
    response = Faraday.get("#{SERVICES[:playlist]}/playlists") do |req|
      req.headers["Authorization"] = "Bearer #{session[:jwt].to_s.strip}"
    end

    if response.status.between?(200, 299)
      parsed = JSON.parse(response.body)
      @playlists = parsed.is_a?(Array) ? parsed : []
    else
      @playlists = []
      @error = "Unable to load playlists"
    end
  end

  def new
  end

  def create
    response = Faraday.post("#{SERVICES[:playlist]}/playlists") do |req|
      req.headers["Authorization"] = "Bearer #{session[:jwt].to_s.strip}"
      req.body = {
        name: params[:name]
      }
    end

    if response.status.between?(200, 299)
      flash[:notice] = "Playlist created."
      redirect_to playlists_path
    else
      parsed = JSON.parse(response.body) rescue {}
      @error = parsed.is_a?(Hash) ? parsed["error"] : "Unable to create playlist"
      render :new
    end
  end

  def show
    response = Faraday.get("#{SERVICES[:playlist]}/playlists/#{params[:id]}") do |req|
      req.headers["Authorization"] = "Bearer #{session[:jwt].to_s.strip}"
    end

    if response.status.between?(200, 299)
      parsed = JSON.parse(response.body)
      @playlist = parsed["playlist"]
      @playlist_songs = parsed["songs"] || []
      
      # Fetch actual song details from music service
      if @playlist_songs.any?
        song_ids = @playlist_songs.map { |ps| ps["song_id"] }
        songs_response = Faraday.get("#{SERVICES[:music]}/songs") do |req|
          req.headers["Authorization"] = "Bearer #{session[:jwt].to_s.strip}"
        end
        
        if songs_response.status.between?(200, 299)
          all_songs = JSON.parse(songs_response.body)
          all_songs = all_songs.is_a?(Array) ? all_songs : []
          @songs = all_songs.select { |s| song_ids.include?(s["id"]) }
        else
          @songs = []
        end
      else
        @songs = []
      end
      
      # Fetch all available songs for adding to playlist
      all_songs_response = Faraday.get("#{SERVICES[:music]}/songs") do |req|
        req.headers["Authorization"] = "Bearer #{session[:jwt].to_s.strip}"
      end
      
      if all_songs_response.status.between?(200, 299)
        result = JSON.parse(all_songs_response.body)
        @available_songs = result.is_a?(Array) ? result : []
      else
        @available_songs = []
      end
    else
      flash[:alert] = "Playlist not found"
      redirect_to playlists_path
    end
  end

  def add_song
    response = Faraday.post("#{SERVICES[:playlist]}/playlists/#{params[:id]}/add_song") do |req|
      req.headers["Authorization"] = "Bearer #{session[:jwt].to_s.strip}"
      req.body = {
        song_id: params[:song_id]
      }
    end

    if response.status.between?(200, 299)
      flash[:notice] = "Song added to playlist."
      redirect_to playlist_path(params[:id])
    else
      flash[:alert] = "Unable to add song to playlist."
      redirect_to playlist_path(params[:id])
    end
  end

  private

  def require_login
    return if session[:jwt].present?

    flash[:alert] = "Please log in first."
    redirect_to login_path
  end
end
