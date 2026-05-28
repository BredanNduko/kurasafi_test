const crypto = require('crypto');

class ZKProofService {
    constructor() {
        this.proofs = new Map();
    }

    generateProof(voterId, candidateId, electionId, secretNullifier) {
        const nullifier = secretNullifier || crypto.randomBytes(32).toString('hex');
        const commitment = crypto.createHash('sha256').update(voterId + nullifier).digest('hex');
        const proof = {
            proofId: `zkp_${Date.now()}_${crypto.randomBytes(8).toString('hex')}`,
            commitment,
            nullifier: crypto.createHash('sha256').update(nullifier).digest('hex'),
            candidateHash: crypto.createHash('sha256').update(String(candidateId)).digest('hex'),
            electionHash: crypto.createHash('sha256').update(electionId).digest('hex'),
            timestamp: Date.now(),
            proofData: crypto.randomBytes(64).toString('hex')
        };
        proof.proofHash = crypto.createHash('sha256').update(JSON.stringify(proof)).digest('hex');
        this.proofs.set(proof.proofHash, { ...proof, used: false });
        return proof;
    }

    verifyProof(proofHash, candidateId, electionId) {
        const proof = this.proofs.get(proofHash);
        if (!proof) return { valid: false, reason: 'Proof not found' };
        if (proof.used) return { valid: false, reason: 'Proof already used' };
        const isValid = proof.candidateHash === crypto.createHash('sha256').update(String(candidateId)).digest('hex') && 
                       proof.electionHash === crypto.createHash('sha256').update(electionId).digest('hex');
        if (isValid) {
            proof.used = true;
            this.proofs.set(proofHash, proof);
        }
        return { valid: isValid, proof };
    }

    generateNullifier(voterId, electionId) {
        return crypto.createHash('sha256').update(`${voterId}:${electionId}:${Date.now()}`).digest('hex');
    }

    verifyNullifier(nullifier, voterId, electionId) {
        const expectedNullifier = crypto.createHash('sha256').update(`${voterId}:${electionId}`).digest('hex');
        return nullifier === expectedNullifier;
    }

    getProofStatus(proofHash) {
        const proof = this.proofs.get(proofHash);
        return proof ? { exists: true, used: proof.used, timestamp: proof.timestamp } : { exists: false };
    }
}

module.exports = new ZKProofService();