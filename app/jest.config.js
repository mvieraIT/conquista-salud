module.exports = {
    preset: 'react-native',
    moduleFileExtensions: ['ts', 'tsx', 'js', 'jsx', 'json'],
    transformIgnorePatterns: [
        'node_modules/(?!(react-native|@react-native|expo|@expo|@rnmapbox|@supabase)/)',
    ],
    setupFilesAfterEnv: ['@testing-library/jest-native/extend-expect'],
    testMatch: ['**/__tests__/**/*.test.(ts|tsx|js)'],
    collectCoverageFrom: [
        'src/**/*.{ts,tsx}',
        '!src/**/*.d.ts',
        '!src/**/*.test.{ts,tsx}',
    ],
    testEnvironment: 'node',
};
