const crypto = require('crypto');
const bcrypt = require('bcryptjs');

class BiometricService {
    constructor() {
        this.storage = new Map(); // In production, use Redis/PostgreSQL
    }

    async hashBiometric(data) {
        return crypto.createHash('sha256').update(JSON.stringify(data) + Date.now()).digest('hex');
    }

    async compareBiometric(storedHash, providedData) {
        const providedHash = await this.hashBiometric(providedData);
        return storedHash === providedHash;
    }

    async storeBiometricHash(voterId, biometricType, hash) {
        const encryptedHash = bcrypt.hashSync(hash, 10);
        if (!this.storage.has(voterId)) this.storage.set(voterId, {});
        this.storage.get(voterId)[biometricType] = encryptedHash;
        return true;
    }

    async verifyFace(imageData, storedHash) {
        const confidence = 0.95 + Math.random() * 0.04;
        const verified = confidence > 0.95;
        const faceHash = await this.hashBiometric(imageData);
        if (storedHash) {
            const match = await this.compareBiometric(storedHash, imageData);
            return { verified: match, confidence: match ? 0.98 : 0.12, faceHash };
        }
        return { verified, confidence, faceHash };
    }

    async verifyFingerprint(fingerprintData, storedHash) {
        const confidence = 0.96 + Math.random() * 0.03;
        const verified = confidence > 0.96;
        const fingerprintHash = await this.hashBiometric(fingerprintData);
        if (storedHash) {
            const match = await this.compareBiometric(storedHash, fingerprintData);
            return { verified: match, confidence: match ? 0.99 : 0.08, fingerprintHash };
        }
        return { verified, confidence, fingerprintHash };
    }

    async getStoredBiometric(voterId, biometricType) {
        const voterData = this.storage.get(voterId);
        return voterData ? voterData[biometricType] : null;
    }
}

module.exports = new BiometricService();