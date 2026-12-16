db = db.getSiblingDB('reeldock_mongo');

// Latest notes for one kit
db.gear_notes.find({ kitTag: 'MW-CAM-001' }).sort({ createdAt: -1 }).limit(5);

// Low ratings that may need service
db.gear_notes.find({ stars: { $lte: 2 } }).sort({ createdAt: -1 }).limit(10);

// Counts
print('gear_notes', db.gear_notes.countDocuments());
print('desk_events', db.desk_events.countDocuments());
