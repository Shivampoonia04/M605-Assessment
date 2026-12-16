db = db.getSiblingDB('reeldock_mongo');

db.gear_notes.createIndex({ kitTag: 1, createdAt: -1 });
db.gear_notes.createIndex({ campusId: 1 });
db.gear_notes.createIndex({ stars: -1 });

db.desk_events.createIndex({ eventType: 1, createdAt: -1 });

print('indexes created');
db.gear_notes.getIndexes();
