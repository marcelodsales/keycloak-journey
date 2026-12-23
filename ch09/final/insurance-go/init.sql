CREATE TABLE IF NOT EXISTS policyholders (
    id SERIAL PRIMARY KEY,
    policy_number VARCHAR(20) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    pin_hash VARCHAR(100) NOT NULL,
    status VARCHAR(20) DEFAULT 'ACTIVE'
);

CREATE TABLE IF NOT EXISTS policies (
    id SERIAL PRIMARY KEY,
    policy_number VARCHAR(20) NOT NULL REFERENCES policyholders(policy_number),
    product_type VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    premium NUMERIC(10,2) NOT NULL,
    status VARCHAR(20) DEFAULT 'ACTIVE'
);

CREATE TABLE IF NOT EXISTS claims (
    id SERIAL PRIMARY KEY,
    claim_number VARCHAR(20) UNIQUE NOT NULL,
    policy_number VARCHAR(20) NOT NULL,
    claim_date DATE NOT NULL,
    description VARCHAR(200) NOT NULL,
    amount NUMERIC(10,2) NOT NULL,
    status VARCHAR(20) DEFAULT 'OPEN'
);

-- Policyholders (PIN: password123, bcrypt hash)
INSERT INTO policyholders (policy_number, full_name, email, pin_hash, status) VALUES
('POL-2024-00001', 'Davide Ferretti', 'davide.ferretti@mediterranean-insurance.eu', '$2a$10$RL.RKIe1GkapvWcqhLtq8ec2Jx4KpnVCuFDZFGq2Gh1aZhTbYlesm', 'ACTIVE'),
('POL-2024-00002', 'Giulia Marini', 'giulia.marini@mediterranean-insurance.eu', '$2a$10$RL.RKIe1GkapvWcqhLtq8ec2Jx4KpnVCuFDZFGq2Gh1aZhTbYlesm', 'ACTIVE'),
('POL-2024-00003', 'Matteo Lombardi', 'matteo.lombardi@mediterranean-insurance.eu', '$2a$10$RL.RKIe1GkapvWcqhLtq8ec2Jx4KpnVCuFDZFGq2Gh1aZhTbYlesm', 'ACTIVE'),
('POL-2024-00004', 'Beatrice Conti', 'beatrice.conti@mediterranean-insurance.eu', '$2a$10$RL.RKIe1GkapvWcqhLtq8ec2Jx4KpnVCuFDZFGq2Gh1aZhTbYlesm', 'SUSPENDED')
ON CONFLICT DO NOTHING;

-- Policies
INSERT INTO policies (policy_number, product_type, start_date, end_date, premium, status) VALUES
('POL-2024-00001', 'Auto', '2024-01-15', '2025-01-14', 1200.00, 'ACTIVE'),
('POL-2024-00001', 'Home', '2024-03-01', '2025-02-28', 850.00, 'ACTIVE'),
('POL-2024-00002', 'Life', '2024-06-01', '2025-05-31', 2400.00, 'ACTIVE'),
('POL-2024-00002', 'Auto', '2024-02-10', '2025-02-09', 980.00, 'ACTIVE'),
('POL-2024-00003', 'Home', '2024-04-01', '2025-03-31', 750.00, 'ACTIVE')
ON CONFLICT DO NOTHING;

-- Claims
INSERT INTO claims (claim_number, policy_number, claim_date, description, amount, status) VALUES
('CLM-2024-001', 'POL-2024-00001', '2024-08-15', 'Rear-end collision, bumper replacement', 3200.00, 'APPROVED'),
('CLM-2024-002', 'POL-2024-00001', '2024-11-02', 'Water damage from pipe burst', 8500.00, 'OPEN'),
('CLM-2024-003', 'POL-2024-00002', '2024-09-20', 'Windshield crack from road debris', 450.00, 'APPROVED'),
('CLM-2024-004', 'POL-2024-00003', '2024-10-10', 'Roof damage from storm', 12000.00, 'UNDER_REVIEW')
ON CONFLICT DO NOTHING;
