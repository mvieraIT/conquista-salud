/**
 * Conquista Salud - Mobile App (Versión Mínima)
 * Sprint 0 - Hello World SIN mapa (temporalmente)
 * 
 * Esta es una versión ultra-simplificada para verificar que Expo funciona
 * Una vez que esto funcione, agregaremos el mapa
 */

import React, { useState, useEffect } from 'react';
import { StyleSheet, View, Text, Button, ScrollView } from 'react-native';
import { StatusBar } from 'expo-status-bar';
import * as Location from 'expo-location';

export default function App() {
    const [location, setLocation] = useState<Location.LocationObject | null>(null);
    const [loading, setLoading] = useState(false);
    const [errorMsg, setErrorMsg] = useState<string | null>(null);

    /**
     * Request location permission and get current location
     */
    const requestLocationPermission = async () => {
        setLoading(true);
        setErrorMsg(null);

        try {
            // Request foreground location permission
            const { status } = await Location.requestForegroundPermissionsAsync();

            if (status !== 'granted') {
                setErrorMsg('Permiso de ubicación denegado');
                setLoading(false);
                return;
            }

            // Get current position
            const currentLocation = await Location.getCurrentPositionAsync({
                accuracy: Location.Accuracy.High,
            });

            setLocation(currentLocation);
            setLoading(false);
        } catch (error) {
            console.error('Error getting location:', error);
            setErrorMsg('Error obteniendo ubicación: ' + String(error));
            setLoading(false);
        }
    };

    return (
        <View style={styles.container}>
            <StatusBar style="auto" />

            {/* Header */}
            <View style={styles.header}>
                <Text style={styles.title}>🏆 Conquista Salud</Text>
                <Text style={styles.subtitle}>Sprint 0 - Versión Mínima</Text>
            </View>

            {/* Content */}
            <ScrollView style={styles.content} contentContainerStyle={styles.contentContainer}>
                <Text style={styles.welcomeText}>
                    ¡Bienvenido a Conquista Salud! 🎉
                </Text>

                <Text style={styles.infoText}>
                    Esta es la versión mínima funcional del MVP.
                </Text>

                <View style={styles.section}>
                    <Text style={styles.sectionTitle}>Estado de Ubicación:</Text>

                    {!location && !loading && !errorMsg && (
                        <Button
                            title="Obtener Mi Ubicación"
                            onPress={requestLocationPermission}
                            color="#4A90E2"
                        />
                    )}

                    {loading && (
                        <Text style={styles.loadingText}>⏳ Obteniendo ubicación...</Text>
                    )}

                    {errorMsg && (
                        <View style={styles.errorBox}>
                            <Text style={styles.errorText}>❌ {errorMsg}</Text>
                            <Button
                                title="Intentar de nuevo"
                                onPress={requestLocationPermission}
                                color="#E74C3C"
                            />
                        </View>
                    )}

                    {location && !loading && (
                        <View style={styles.successBox}>
                            <Text style={styles.successText}>✅ Ubicación obtenida</Text>
                            <Text style={styles.coordText}>
                                📍 Latitud: {location.coords.latitude.toFixed(6)}
                            </Text>
                            <Text style={styles.coordText}>
                                📍 Longitud: {location.coords.longitude.toFixed(6)}
                            </Text>
                            <Text style={styles.coordText}>
                                🎯 Precisión: {location.coords.accuracy?.toFixed(0)}m
                            </Text>
                            <Button
                                title="Actualizar ubicación"
                                onPress={requestLocationPermission}
                                color="#27AE60"
                            />
                        </View>
                    )}
                </View>

                <View style={styles.section}>
                    <Text style={styles.sectionTitle}>✅ Funcionalidades Verificadas:</Text>
                    <Text style={styles.checkItem}>✓ Expo funciona correctamente</Text>
                    <Text style={styles.checkItem}>✓ React Native cargado</Text>
                    <Text style={styles.checkItem}>✓ Permisos de ubicación</Text>
                    <Text style={styles.checkItem}>✓ GPS funcional</Text>
                </View>

                <View style={styles.section}>
                    <Text style={styles.sectionTitle}>⏳ Próximos pasos:</Text>
                    <Text style={styles.todoItem}>• Agregar visualización de mapa</Text>
                    <Text style={styles.todoItem}>• Integrar Supabase</Text>
                    <Text style={styles.todoItem}>• Dibujar zonas</Text>
                </View>
            </ScrollView>

            {/* Footer */}
            <View style={styles.footer}>
                <Text style={styles.footerText}>Sprint 0 - MVP Setup ✅</Text>
            </View>
        </View>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: '#F5F5F5',
    },
    header: {
        backgroundColor: '#4A90E2',
        padding: 20,
        paddingTop: 50,
        alignItems: 'center',
        shadowColor: '#000',
        shadowOffset: { width: 0, height: 2 },
        shadowOpacity: 0.2,
        shadowRadius: 4,
        elevation: 5,
    },
    title: {
        fontSize: 28,
        fontWeight: 'bold',
        color: '#fff',
    },
    subtitle: {
        fontSize: 14,
        color: '#E0E0E0',
        marginTop: 4,
    },
    content: {
        flex: 1,
    },
    contentContainer: {
        padding: 20,
    },
    welcomeText: {
        fontSize: 24,
        fontWeight: 'bold',
        color: '#333',
        textAlign: 'center',
        marginBottom: 10,
    },
    infoText: {
        fontSize: 16,
        color: '#666',
        textAlign: 'center',
        marginBottom: 30,
    },
    section: {
        backgroundColor: '#fff',
        padding: 20,
        borderRadius: 10,
        marginBottom: 20,
        shadowColor: '#000',
        shadowOffset: { width: 0, height: 1 },
        shadowOpacity: 0.1,
        shadowRadius: 2,
        elevation: 2,
    },
    sectionTitle: {
        fontSize: 18,
        fontWeight: 'bold',
        color: '#333',
        marginBottom: 15,
    },
    loadingText: {
        fontSize: 16,
        color: '#4A90E2',
        textAlign: 'center',
        padding: 20,
    },
    errorBox: {
        backgroundColor: '#FFE5E5',
        padding: 15,
        borderRadius: 8,
    },
    errorText: {
        fontSize: 14,
        color: '#E74C3C',
        marginBottom: 10,
    },
    successBox: {
        backgroundColor: '#E8F5E9',
        padding: 15,
        borderRadius: 8,
    },
    successText: {
        fontSize: 16,
        fontWeight: 'bold',
        color: '#27AE60',
        marginBottom: 10,
    },
    coordText: {
        fontSize: 14,
        color: '#333',
        marginBottom: 5,
        fontFamily: 'monospace',
    },
    checkItem: {
        fontSize: 14,
        color: '#27AE60',
        marginBottom: 8,
    },
    todoItem: {
        fontSize: 14,
        color: '#666',
        marginBottom: 8,
    },
    footer: {
        backgroundColor: '#333',
        padding: 15,
        alignItems: 'center',
    },
    footerText: {
        color: '#fff',
        fontSize: 12,
    },
});
