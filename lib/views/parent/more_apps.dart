/// "Rate this app" and "More from HomiLabs" in the Parent Zone (behind the
/// parent gate). Only other free, ad-free HomiLabs apps for children are
/// listed. Names are store titles, so they are not translated.
const moreApps = [
  (name: 'Sensory SafeScape: Autism Calm', package: 'com.homilabs.safescape'),
  (name: 'Sound Painter: Color My Voice', package: 'com.homilabs.soundpainter'),
  (name: 'Rhythm Workshop: Toddler Games', package: 'com.homilabs.rhythmworkshop'),
];

const ownPackage = 'com.homilabs.echosteps';

/// A Play link tagged so Play Console reports installs that came from this app.
String playLink(String package) =>
    'https://play.google.com/store/apps/details?id=$package'
    '&referrer=utm_source%3Dechosteps%26utm_medium%3Dapp%26utm_campaign%3Dcrosspromo';
