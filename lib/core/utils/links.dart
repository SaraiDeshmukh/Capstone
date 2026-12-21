import 'package:web/web.dart' as web;

/// Public page that explains what ReadFlow is and the research behind it.
const howItWorksUrl = 'https://saraideshmukh7.github.io/readflowsaraiquest/';

/// The app itself, for invitations.
const appUrl = 'https://readflow.sarai.quest';

/// Opens [url] in a new tab.
void openLink(String url) => web.window.open(url, '_blank', 'noopener');
