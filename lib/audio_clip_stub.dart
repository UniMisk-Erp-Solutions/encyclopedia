/// Plays a clip in the browser. Not used outside the web (the Android app has
/// its own native player), so this does nothing.
bool get webAudio => false;

void playClip(String url, void Function() onEnded, void Function() onError) {}

void stopClip() {}
