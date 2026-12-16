db = db.getSiblingDB('reeldock_mongo');

// Average stars by kit
db.gear_notes.aggregate([
  { $group: { _id: '$kitTag', avgStars: { $avg: '$stars' }, n: { $sum: 1 } } },
  { $sort: { avgStars: 1 } },
  { $limit: 10 }
]);

// Condition breakdown
db.gear_notes.aggregate([
  { $group: { _id: '$condition', n: { $sum: 1 } } },
  { $sort: { n: -1 } }
]);

// Desk event volume by type
db.desk_events.aggregate([
  { $group: { _id: '$eventType', n: { $sum: 1 } } },
  { $sort: { n: -1 } }
]);
