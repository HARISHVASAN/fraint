import React from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { Redirect } from 'expo-router';

export default function IndexScreen() {
  return (
    <View style={styles.container}>
      <Text style={styles.title}>🚗💨 Miles2Smiles</Text>
      <Text style={styles.subtitle}>Welcome to your ride-sharing app!</Text>
      <Text style={styles.description}>
        This is a simplified version to get you started quickly.
      </Text>
      <Text style={styles.note}>
        To access the full app, navigate to the auth screen.
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#007AFF',
    padding: 20,
  },
  title: {
    fontSize: 32,
    fontWeight: 'bold',
    color: 'white',
    marginBottom: 16,
    textAlign: 'center',
  },
  subtitle: {
    fontSize: 18,
    color: 'white',
    marginBottom: 16,
    textAlign: 'center',
  },
  description: {
    fontSize: 16,
    color: 'white',
    marginBottom: 16,
    textAlign: 'center',
    opacity: 0.9,
  },
  note: {
    fontSize: 14,
    color: 'white',
    textAlign: 'center',
    opacity: 0.8,
  },
});

