# Reels-stopp

iPhone-app som visar Instagram och YouTube och stänger av Reels och Shorts när dagens tidsgräns är nådd. Resten av sajterna fungerar som vanligt.

- Bara tid på Reels- och Shorts-sidor räknas. Gränsen är gemensam, 15 minuter från början, och ändras under Tidsgräns.
- Räknaren nollställs vid midnatt. Allt sparas på telefonen.
- Reglerna för vad som döljs finns i `ReelsStopp/blocker.js`.

## Installera på din iPhone (Mac med Xcode krävs)

1. Öppna `ReelsStopp.xcodeproj` i Xcode.
2. Välj ditt Apple-konto under Signing & Capabilities. Byt Bundle Identifier om Xcode säger att den är upptagen.
3. Anslut telefonen, välj den högst upp och tryck på Run.

Med ett gratis Apple-konto slutar appen starta efter sju dagar. Kör den då från Xcode igen.
