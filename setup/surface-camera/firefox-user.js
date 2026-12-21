// WebRTC takes cameras from PipeWire (libcamera) instead of raw /dev/video*
// nodes; the Surface Pro 8 front camera only works that way. Off by default
// in Firefox 162, read once at startup.
user_pref("media.webrtc.camera.allow-pipewire", true);
