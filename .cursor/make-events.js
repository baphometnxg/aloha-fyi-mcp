// Generates data/hawaii-events.json with a small, date-relative sample of Hawaii
// events for local development. The search_hawaii_events tool reads this file
// (path: <repo>/data/hawaii-events.json) and filters to events within the next
// N days, so dates are generated relative to "today" to keep the sample fresh.
const fs = require("fs");
const path = require("path");

function iso(daysFromNow) {
  const d = new Date();
  d.setDate(d.getDate() + daysFromNow);
  return d.toISOString().slice(0, 10);
}

const events = [
  { name: "Waikiki Sunset Luau & Fire Show", date: iso(1), time: "6:00 PM", venue: "Royal Hawaiian Beach", island: "oahu", event_type: "luau", price: "$95", url: "https://example.com/events/waikiki-luau", description: "Traditional Hawaiian luau with fire knife dancing and island buffet." },
  { name: "Honolulu Live Music Night", date: iso(2), time: "8:00 PM", venue: "Blue Note Hawaii", island: "oahu", event_type: "concert", price: "$45", url: "https://example.com/events/blue-note", description: "Live jazz and Hawaiian slack-key guitar performance." },
  { name: "Kakaako Farmers & Food Festival", date: iso(3), time: "9:00 AM", venue: "Kakaako Waterfront Park", island: "oahu", event_type: "food festival", price: "Free", url: "https://example.com/events/kakaako-food", description: "Local food trucks, produce, and live music by the water." },
  { name: "Maui Ocean Nights Concert", date: iso(2), time: "7:30 PM", venue: "Maui Arts & Cultural Center", island: "maui", event_type: "concert", price: "$60", url: "https://example.com/events/maui-concert", description: "Contemporary Hawaiian artists live in Kahului." },
  { name: "Lahaina Friday Art Walk", date: iso(4), time: "5:00 PM", venue: "Front Street", island: "maui", event_type: "festival", price: "Free", url: "https://example.com/events/lahaina-art-walk", description: "Galleries, street performers, and local artisans along historic Front Street." },
  { name: "Kona Coffee & Live Music Evening", date: iso(3), time: "6:30 PM", venue: "Kailua-Kona Pier", island: "big_island", event_type: "food festival", price: "$25", url: "https://example.com/events/kona-coffee", description: "Sample Kona coffee with live acoustic music at sunset." },
  { name: "Hilo Town Night Market", date: iso(5), time: "5:00 PM", venue: "Downtown Hilo", island: "big_island", event_type: "market", price: "Free", url: "https://example.com/events/hilo-market", description: "Local crafts, food vendors, and live entertainment." },
  { name: "Kauai Beach Bonfire Luau", date: iso(4), time: "6:00 PM", venue: "Poipu Beach", island: "kauai", event_type: "luau", price: "$89", url: "https://example.com/events/kauai-luau", description: "Beachfront luau with hula, fire dancing, and a Hawaiian feast." },
  { name: "Princeville Sunset Concert Series", date: iso(6), time: "7:00 PM", venue: "Princeville Center", island: "kauai", event_type: "concert", price: "$35", url: "https://example.com/events/princeville-concert", description: "Outdoor concert overlooking Hanalei Bay." },
  { name: "North Shore Surf Film Festival", date: iso(6), time: "7:30 PM", venue: "Haleiwa Beach Park", island: "oahu", event_type: "festival", price: "$20", url: "https://example.com/events/surf-film", description: "Outdoor screening of classic and new surf films under the stars." }
];

const outDir = path.resolve(__dirname, "..", "data");
fs.mkdirSync(outDir, { recursive: true });
const outFile = path.join(outDir, "hawaii-events.json");
fs.writeFileSync(outFile, JSON.stringify(events, null, 2));
console.log(`[make-events] wrote ${events.length} events to ${outFile}`);
