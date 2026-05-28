-- BlockVote PostgreSQL Schema

CREATE TABLE IF NOT EXISTS voters (
    id SERIAL PRIMARY KEY,
    voter_id VARCHAR(100) UNIQUE NOT NULL,
    wallet_address VARCHAR(100) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    national_id_hash VARCHAR(255) NOT NULL,
    email VARCHAR(200),
    biometric_hash VARCHAR(255),
    face_hash VARCHAR(255),
    fingerprint_hash VARCHAR(255),
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    has_voted BOOLEAN DEFAULT FALSE,
    last_login TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS elections (
    id SERIAL PRIMARY KEY,
    election_id VARCHAR(100) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    contract_address VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100),
    status VARCHAR(50) DEFAULT 'pending',
    total_votes INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS candidates (
    id SERIAL PRIMARY KEY,
    election_id VARCHAR(100) REFERENCES elections(election_id),
    candidate_id VARCHAR(100) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    party VARCHAR(200),
    manifesto TEXT,
    image_ipfs_hash VARCHAR(100),
    vote_count INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS transactions (
    id SERIAL PRIMARY KEY,
    transaction_hash VARCHAR(100) UNIQUE NOT NULL,
    block_number BIGINT,
    voter_id VARCHAR(100),
    election_id VARCHAR(100),
    action VARCHAR(50),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    confirmed BOOLEAN DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS audit_log (
    id SERIAL PRIMARY KEY,
    log_id VARCHAR(100) UNIQUE NOT NULL,
    action VARCHAR(100),
    actor VARCHAR(100),
    details JSONB,
    ip_address INET,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS zk_proofs (
    id SERIAL PRIMARY KEY,
    vote_hash VARCHAR(100) UNIQUE NOT NULL,
    proof_hash VARCHAR(100) NOT NULL,
    public_signals JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_voters_wallet ON voters(wallet_address);
CREATE INDEX idx_elections_dates ON elections(start_time, end_time);
CREATE INDEX idx_transactions_voter ON transactions(voter_id);
CREATE INDEX idx_audit_actor ON audit_log(actor);

CREATE VIEW voter_turnout AS
SELECT e.election_id, e.name, COUNT(DISTINCT v.voter_id) as total_registered,
       COUNT(DISTINCT CASE WHEN v.has_voted THEN v.voter_id END) as voted_count,
       ROUND(COUNT(DISTINCT CASE WHEN v.has_voted THEN v.voter_id END)::numeric / 
             COUNT(DISTINCT v.voter_id)::numeric * 100, 2) as turnout_percentage
FROM elections e CROSS JOIN voters v GROUP BY e.election_id, e.name;