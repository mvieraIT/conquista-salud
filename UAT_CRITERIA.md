# User Acceptance Testing (UAT) Criteria - Sprint 0

## Overview
This document defines the acceptance criteria for Sprint 0 deliverables. Each criterion must be verified before considering the sprint complete.

---

## 1. Project Structure ✅

**Criterion**: Monorepo structure is properly organized with clear separation of concerns.

**Acceptance Tests**:
- [ ] Root directory contains `package.json` with workspace configuration
- [ ] `app/` directory exists with React Native (Expo) project
- [ ] `database/` directory exists with SQL scripts
- [ ] `.gitignore` properly excludes `node_modules`, `.env`, and build artifacts
- [ ] `README.md` contains setup instructions

**Verification Method**: Visual inspection of directory structure

---

## 2. Database Schema & PostGIS 🗄️

**Criterion**: Supabase database is configured with PostGIS and all required tables.

**Acceptance Tests**:
- [ ] PostGIS extension is enabled
- [ ] `users` table exists and extends `auth.users`
- [ ] `zones` table exists with `geometry` column of type `POLYGON`
- [ ] GIST spatial index exists on `zones.geometry`
- [ ] `created_at` and `updated_at` timestamps are auto-managed

**Verification Commands**:
```sql
-- Verify PostGIS
SELECT PostGIS_version();

-- Verify tables
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' AND table_name IN ('users', 'zones');

-- Verify GIST index
SELECT indexname, tablename FROM pg_indexes 
WHERE tablename = 'zones' AND indexdef LIKE '%USING gist%';
```

**Expected Results**: All queries return positive results

---

## 3. Row Level Security (RLS) 🔐

**Criterion**: RLS policies prevent unauthorized zone modifications while allowing read access.

**Acceptance Tests**:
- [ ] RLS is enabled on `zones` table
- [ ] SELECT policy allows all authenticated users to view zones
- [ ] INSERT policy only allows users to create zones for themselves
- [ ] UPDATE policy only allows users to modify their own zones
- [ ] DELETE policy only allows users to delete their own zones

**Verification Method**:
1. Create two test users (User A and User B)
2. User A creates a zone
3. User B can **see** User A's zone ✅
4. User B **cannot** edit User A's zone ❌
5. User B can create their own zone ✅

**Verification Commands**:
```sql
-- Check RLS is enabled
SELECT tablename, rowsecurity FROM pg_tables 
WHERE schemaname = 'public' AND tablename = 'zones';

-- List policies
SELECT * FROM pg_policies WHERE tablename = 'zones';
```

---

## 4. Centroid-Based Dispute Logic 📐

**Criterion**: Dispute detection uses the centroid rule (`ST_Contains` + `ST_Centroid`).

**Acceptance Tests**:
- [ ] Helper function `check_zone_dispute` exists in database
- [ ] Function returns `true` when retador polygon contains existing zone's centroid
- [ ] Function returns `false` when retador polygon does NOT contain centroid

**Verification Method**:
```sql
-- Test case 1: Retador contains centroid (should return true)
SELECT ST_Contains(
  ST_GeomFromText('POLYGON((0 0, 10 0, 10 10, 0 10, 0 0))', 4326),
  ST_Centroid(ST_GeomFromText('POLYGON((4 4, 6 4, 6 6, 4 6, 4 4))', 4326))
) AS disputa_activa;  -- Expected: true

-- Test case 2: Retador does NOT contain centroid (should return false)
SELECT ST_Contains(
  ST_GeomFromText('POLYGON((0 0, 2 0, 2 2, 0 2, 0 0))', 4326),
  ST_Centroid(ST_GeomFromText('POLYGON((8 8, 10 8, 10 10, 8 10, 8 8))', 4326))
) AS disputa_activa;  -- Expected: false
```

---

## 5. Mobile App - Hello World Map 📱

**Criterion**: Expo app displays an interactive map with user's current location.

**Acceptance Tests**:
- [ ] App installs successfully via Expo Go
- [ ] Location permission is requested on first launch
- [ ] Map renders without errors
- [ ] User's current location is displayed with a marker/dot
- [ ] Map is interactive (pan, zoom, rotate)
- [ ] No crashes or console errors in Metro bundler

**Verification Method**: Manual testing on physical device

**Test Steps**:
1. Run `npm start` in `app/` directory
2. Scan QR code with Expo Go app
3. Grant location permission when prompted
4. Verify map loads (should see MapLibre attribution)
5. Verify blue dot appears at current location
6. Test pan gesture (drag map)
7. Test zoom gesture (pinch to zoom)

**Expected Behavior**:
- Map loads within 3 seconds
- Location marker appears within 5 seconds
- Smooth 60fps interactions
- No error modals or crashes

---

## 6. Environment Configuration ⚙️

**Criterion**: Environment variables are properly configured for Supabase connection.

**Acceptance Tests**:
- [ ] `.env.example` file exists in `app/` directory
- [ ] `.env` file is in `.gitignore` (security check)
- [ ] `app/src/config/supabase.ts` correctly initializes Supabase client
- [ ] App can connect to Supabase (no network errors)

**Verification Method**:
1. Check `.env` file contains valid Supabase URL and anon key
2. Run app and check Metro logs for successful Supabase connection
3. Verify `.env` is NOT committed to Git

---

## 7. Testing Infrastructure 🧪

**Criterion**: Jest is configured and unit tests pass.

**Acceptance Tests**:
- [ ] `jest.config.js` exists in `app/` directory
- [ ] Test files exist in `app/__tests__/` directory
- [ ] Running `npm test` executes all tests
- [ ] All tests pass with green checkmarks
- [ ] Code coverage report is generated

**Verification Commands**:
```bash
cd app
npm test
```

**Expected Output**: All tests pass (0 failures)

---

## 8. Documentation 📖

**Criterion**: All setup and development documentation is complete and accurate.

**Acceptance Tests**:
- [ ] `README.md` contains setup instructions
- [ ] `database/README.md` explains SQL schema
- [ ] `UAT_CRITERIA.md` (this file) defines acceptance criteria
- [ ] Code comments explain geospatial logic
- [ ] Environment variable template (`.env.example`) is documented

**Verification Method**: Peer review and new developer onboarding test

---

## ✅ Sprint 0 Sign-Off

**Definition of Done**: All criteria above are met and verified.

**Stakeholder Approval**:
- [ ] Product Owner reviewed and approved
- [ ] Technical Lead verified all tests pass
- [ ] QA Engineer validated on physical device
- [ ] DevOps confirmed environment setup works

**Sign-Off Date**: ______________

**Next Sprint**: User authentication, zone drawing, and dispute visualization
