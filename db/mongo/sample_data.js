// Insert 100+ gear_notes and 100+ desk_events
db = db.getSiblingDB('reeldock_mongo');

const kits = [];
for (let i = 1; i <= 120; i++) {
  kits.push('MW-CAM-' + String(i).padStart(3, '0'));
}
const campuses = [];
for (let i = 0; i < 120; i++) {
  campuses.push(i === 0 ? 'GH1061529' : 'GH' + String(2000000 + i));
}
const tags = ['scratch', 'battery', 'clean', 'cable', 'lens-cap', 'noisy'];
const conditions = ['good', 'fair', 'needs-service'];

const notes = [];
for (let i = 0; i < 120; i++) {
  notes.push({
    kitTag: kits[i % kits.length],
    campusId: campuses[i % campuses.length],
    stars: NumberInt(1 + (i % 5)),
    note: 'Post-loan note #' + (i + 1) + ' from Media Wing desk',
    tags: [tags[i % tags.length], tags[(i + 2) % tags.length]],
    condition: conditions[i % conditions.length],
    createdAt: new Date(2026, 2, 1 + (i % 28), 10, i % 60)
  });
}
db.gear_notes.deleteMany({});
db.gear_notes.insertMany(notes);

const events = [];
for (let i = 0; i < 120; i++) {
  events.push({
    eventType: i % 3 === 0 ? 'CHECKOUT' : (i % 3 === 1 ? 'RETURN' : 'SERVICE'),
    message: 'Desk event ' + (i + 1),
    meta: { bay: 'Colour Bay', seq: i + 1 },
    createdAt: new Date(2026, 3, 1 + (i % 27), 9, i % 60)
  });
}
db.desk_events.deleteMany({});
db.desk_events.insertMany(events);

print('gear_notes', db.gear_notes.countDocuments());
print('desk_events', db.desk_events.countDocuments());
