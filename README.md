# Conquista Salud - MVP

![Version](https://img.shields.io/badge/version-0.1.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)

Aplicación móvil de conquista territorial gamificada enfocada en promover hábitos saludables mediante geolocalización.

## 🏗️ Arquitectura

**Monorepo Structure:**
```
conquista-salud/
├── app/              # React Native (Expo) mobile app
├── database/         # Supabase SQL schemas and migrations
├── package.json      # Root workspace configuration
└── README.md
```

## 🚀 Tech Stack

- **Frontend**: React Native + Expo
- **Backend**: Supabase (PostgreSQL + PostGIS)
- **Maps**: MapLibre GL (open-source)
- **Auth**: Supabase Auth
- **Testing**: Jest + React Native Testing Library

## 📋 Prerequisites

- Node.js 18+ and npm
- Expo CLI: `npm install -g expo-cli`
- Expo Go app on your mobile device
- Supabase account (free tier)

## 🔧 Setup Instructions

### 1. Clone and Install

```bash
git clone <repository-url>
cd conquista-salud
npm install
```

### 2. Database Setup

1. Create a new Supabase project at https://supabase.com
2. Go to SQL Editor in your Supabase dashboard
3. Run the scripts in order:
   - `database/schema.sql` (creates tables, indexes, RLS policies)
   - `database/seed.sql` (optional: test data)

### 3. Mobile App Configuration

```bash
cd app
npm install
cp .env.example .env
```

Edit `app/.env` with your Supabase credentials:
```
EXPO_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
EXPO_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
```

### 4. Run the App

```bash
npm start
# or from root: npm run app
```

Scan the QR code with Expo Go app on your device.

## 🧪 Testing

Run unit tests:
```bash
npm test
```

## 📐 Geospatial Logic - Regla del Centroide

En la Fase 1 (MVP), las disputas territoriales se determinan mediante la **Regla del Centroide**:

> Una zona puede ser disputada si el polígono del retador contiene el centroide (punto central) de la zona existente.

**SQL Implementation:**
```sql
SELECT ST_Contains(
  retador_geometry, 
  ST_Centroid(zona_existente_geometry)
) AS disputa_activa;
```

**Ventajas:**
- ⚡ Cálculo extremadamente rápido
- 💰 Mínimo consumo de recursos
- 🎯 Lógica clara y predecible

## 🔐 Security - RLS Policies

Las políticas de Row Level Security (RLS) garantizan:

- ✅ Usuarios pueden **ver** todas las zonas (para disputarlas)
- ✅ Usuarios solo pueden **crear/editar** sus propias zonas
- ❌ No se pueden modificar zonas de otros usuarios

## 📝 Development Workflow

### Creating a Feature Branch

```bash
git checkout -b feature/nombre-funcionalidad
# Develop and commit changes
git push origin feature/nombre-funcionalidad
# Create Pull Request on GitHub
```

### Testing Before PR

1. Run unit tests: `npm test`
2. Test on physical device
3. Verify no console errors
4. Check UAT criteria in `UAT_CRITERIA.md`

## 📚 Documentation

- [Implementation Plan](./database/README.md) - Database schema details
- [UAT Criteria](./UAT_CRITERIA.md) - Acceptance testing checklist
- [Supabase Docs](https://supabase.com/docs) - Backend reference
- [Expo Docs](https://docs.expo.dev/) - Mobile framework reference

## 🤝 Contributing

1. Create feature branch from `main`
2. Implement changes with tests
3. Update documentation
4. Submit Pull Request
5. Pass code review and UAT

## 📄 License

MIT License - see LICENSE file for details

---

**Sprint 0 Status**: ✅ Setup Complete  
**Next Sprint**: User authentication and zone drawing
