# Service URL configuration
SERVICES = {
  auth: ENV.fetch('AUTH_SERVICE_URL', 'http://localhost:3001'),
  music: ENV.fetch('MUSIC_SERVICE_URL', 'http://localhost:3002'),
  playlist: ENV.fetch('PLAYLIST_SERVICE_URL', 'http://localhost:3003')
}.freeze
