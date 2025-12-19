/**
 * Supabase Client Configuration
 * 
 * This module initializes and exports the Supabase client for the app.
 * It uses environment variables from .env file.
 */

import 'react-native-url-polyfill/auto';
import { createClient } from '@supabase/supabase-js';
import AsyncStorage from '@react-native-async-storage/async-storage';
import Constants from 'expo-constants';

// Get environment variables
const supabaseUrl = Constants.expoConfig?.extra?.EXPO_PUBLIC_SUPABASE_URL || process.env.EXPO_PUBLIC_SUPABASE_URL;
const supabaseAnonKey = Constants.expoConfig?.extra?.EXPO_PUBLIC_SUPABASE_ANON_KEY || process.env.EXPO_PUBLIC_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
    throw new Error(
        'Missing Supabase environment variables. ' +
        'Please create a .env file with EXPO_PUBLIC_SUPABASE_URL and EXPO_PUBLIC_SUPABASE_ANON_KEY'
    );
}

// Create and export the Supabase client
export const supabase = createClient(supabaseUrl, supabaseAnonKey, {
    auth: {
        storage: AsyncStorage,
        autoRefreshToken: true,
        persistSession: true,
        detectSessionInUrl: false,
    },
});

// Export database types for TypeScript
export type Database = {
    public: {
        Tables: {
            users: {
                Row: {
                    id: string;
                    username: string;
                    full_name: string | null;
                    avatar_url: string | null;
                    total_area_conquered: number;
                    ranking_points: number;
                    created_at: string;
                    updated_at: string;
                };
                Insert: {
                    id: string;
                    username: string;
                    full_name?: string | null;
                    avatar_url?: string | null;
                    total_area_conquered?: number;
                    ranking_points?: number;
                };
                Update: {
                    id?: string;
                    username?: string;
                    full_name?: string | null;
                    avatar_url?: string | null;
                    total_area_conquered?: number;
                    ranking_points?: number;
                };
            };
            zones: {
                Row: {
                    id: string;
                    user_id: string;
                    name: string;
                    description: string | null;
                    geometry: any; // PostGIS geometry
                    area_sqm: number;
                    status: 'active' | 'disputed' | 'conquered' | 'abandoned';
                    disputed_by: string | null;
                    dispute_started_at: string | null;
                    created_at: string;
                    updated_at: string;
                };
                Insert: {
                    id?: string;
                    user_id: string;
                    name: string;
                    description?: string | null;
                    geometry: any;
                    status?: 'active' | 'disputed' | 'conquered' | 'abandoned';
                    disputed_by?: string | null;
                    dispute_started_at?: string | null;
                };
                Update: {
                    id?: string;
                    user_id?: string;
                    name?: string;
                    description?: string | null;
                    geometry?: any;
                    status?: 'active' | 'disputed' | 'conquered' | 'abandoned';
                    disputed_by?: string | null;
                    dispute_started_at?: string | null;
                };
            };
        };
    };
};
