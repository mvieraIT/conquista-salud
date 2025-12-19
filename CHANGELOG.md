# Changelog

All notable changes to Conquista Salud will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-12-19

### 🎉 Initial Release - Sprint 0 Complete

#### Added
- **Project Structure**: Monorepo setup with mobile app and database directories
- **Mobile App (React Native + Expo)**:
  - Location permission handling
  - GPS location display with coordinates
  - Clean UI with header, content sections, and footer
  - Simplified version without map (for better compatibility)
  - ScrollView interface with location status
- **Database (Supabase + PostGIS)**:
  - Complete SQL schema (`database/schema.sql`)
  - `users` table with gamification fields
  - `zones` table with POLYGON geometry (SRID 4326)
  - GIST spatial indexes for performance
  - Row Level Security (RLS) policies
  - Centroid-based dispute detection functions
  - Test data seed script (`database/seed.sql`)
- **Testing**:
  - Jest configuration
  - Unit tests for geospatial logic (8 test cases)
  - Centroid calculation and dispute detection tests
- **Documentation**:
  - Comprehensive README with setup instructions
  - Database documentation with SQL examples
  - UAT criteria for stakeholder validation
  - Quick start guide
  - Troubleshooting guide
  - Changelog (this file)

#### Technical Decisions
- **Simplified App**: Removed react-native-maps and MapLibre to avoid dependency issues
- **Focus on Core**: Version 1.0.0 validates location services and basic app structure
- **Map Integration**: Deferred to v1.1.0 for stability

#### Dependencies
- expo: ~50.0.0
- react-native: 0.73.6
- expo-location: ~16.5.0
- @supabase/supabase-js: ^2.89.0

### Fixed
- Asset loading errors by removing unnecessary icon/splash references
- Platform module resolution by cleaning npm cache
- Dependency version conflicts

---

## [Unreleased] - Roadmap

### Planned for v1.1.0 (Sprint 1)
- [ ] Add map visualization (Google Maps/Apple Maps)
- [ ] User authentication (Sign up / Login)
- [ ] Zone drawing functionality
- [ ] Save zones to Supabase database
- [ ] Display all zones on map

### Planned for v1.2.0 (Sprint 2)
- [ ] Real-time dispute detection
- [ ] Dispute resolution workflow
- [ ] User profiles and rankings
- [ ] Territory statistics

---

## Version History

- **v1.0.0** (2025-12-19): Initial MVP release - Location services working ✅
- **v0.1.0** (2025-12-18): Sprint 0 development (internal)

---

**Legend**:
- Added: New features
- Changed: Changes in existing functionality
- Deprecated: Soon-to-be removed features
- Removed: Removed features
- Fixed: Bug fixes
- Security: Security improvements
