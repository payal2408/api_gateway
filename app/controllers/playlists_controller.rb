class PlaylistsController < ApplicationController
  before_action :require_login

  def index
    response = HTTParty.get(
      "http://localhost:3003/playlists",
      headers: {
        "Authorization" => "Bearer #{session[:jwt].to_s.strip}"
      }
    )

    if response.code.between?(200, 299)
      parsed = response.parsed_response
      @playlists = parsed.is_a?(Array) ? parsed : []
    else
      @playlists = []
      @error = "Unable to load playlists"
    end
  end

  def new
  end

  def create
    response = HTTParty.post(
      "http://localhost:3003/playlists",
      headers: {
        "Authorization" => "Bearer #{session[:jwt].to_s.strip}"
      },
      body: {
        name: params[:name]
      }
    )

    if response.code.between?(200, 299)
      flash[:notice] = "Playlist created."
      redirect_to playlists_path
    else
      parsed = response.parsed_response
      @error = parsed.is_a?(Hash) ? parsed["error"] : "Unable to create playlist"
      render :new
    end
  end

  def show
    response = HTTParty.get(
      "http://localhost:3003/playlists/#{params[:id]}",
      headers: {
        "Authorization" => "Bearer #{session[:jwt].to_s.strip}"
      }
    )

    if response.code.between?(200, 299)
      parsed = response.parsed_response
      @playlist = parsed["playlist"]
      @playlist_songs = parsed["songs"] || []
      
      # Fetch actual song details from music service
      if @playlist_songs.any?
        song_ids = @playlist_songs.map { |ps| ps["song_id"] }
        songs_response = HTTParty.get(
          "http://localhost:3002/songs",
          headers: {
            "Authorization" => "Bearer #{session[:jwt].to_s.strip}"
          }
        )
        
        if songs_response.code.between?(200, 299)
          all_songs = songs_response.parsed_response.is_a?(Array) ? songs_response.parsed_response : []
          @songs = all_songs.select { |s| song_ids.include?(s["id"]) }
        else
          @songs = []
        end
      else
        @songs = []
      end
      
      # Fetch all available songs for adding to playlist
      all_songs_response = HTTParty.get(
        "http://localhost:3002/songs",
        headers: {
          "Authorization" => "Bearer #{session[:jwt].to_s.strip}"
        }
      )
      @available_songs = all_songs_response.code.between?(200, 299) ? (all_songs_response.parsed_response.is_a?(Array) ? all_songs_response.parsed_response : []) : []
    else
      flash[:alert] = "Playlist not found"
      redirect_to playlists_path
    end
  end

  def add_song
    response = HTTParty.post(
      "http://localhost:3003/playlists/#{params[:id]}/add_song",
      headers: {
        "Authorization" => "Bearer #{session[:jwt].to_s.strip}"
      },
      body: {
        song_id: params[:song_id]
      }
    )

    if response.code.between?(200, 299)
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
