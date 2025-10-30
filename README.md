# 🎓 Blockchain Credential Vault

> A tamper-proof system for schools/universities to issue certificates, transcripts, and professional licenses on Bitcoin via Stacks blockchain. Employers can instantly verify authenticity.

## 📋 Overview

The Blockchain Credential Vault is a decentralized smart contract system that enables educational institutions to issue verifiable credentials that cannot be tampered with or forged. Built on the Stacks blockchain, it provides instant verification for employers and other third parties.

## ✨ Features

- 🏫 **Institution Registration**: Register and authorize educational institutions
- 📜 **Credential Issuance**: Issue certificates, transcripts, and licenses
- ✅ **Instant Verification**: Verify credential authenticity in real-time
- 🔒 **Tamper-Proof**: Immutable blockchain storage prevents forgery
- 🚫 **Revocation System**: Institutions can revoke credentials if needed
- 👤 **Recipient Tracking**: Track all credentials for each recipient

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts

### Installation

1. Clone this repository
2. Navigate to the project directory
3. Run `clarinet check` to verify the contract

## 📖 Usage Guide

### For Contract Owner

#### 1. Register an Institution 🏛️

```clarity
(register-institution "Harvard University" 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX0QJT5SB0)
```

#### 2. Authorize/Deauthorize Institution ✅❌

```clarity
(authorize-institution u1 true)  ;; Authorize
(authorize-institution u1 false) ;; Deauthorize
```

### For Educational Institutions

#### Issue a Credential 📋

```clarity
(issue-credential 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKQBMS0S  ;; recipient
  "Bachelor of Science"                         ;; credential type
  0x1234567890abcdef...                        ;; credential hash
  "Computer Science, GPA: 3.85, Graduated: 2024" ;; metadata
)
```

#### Revoke a Credential 🚫

```clarity
(revoke-credential u1)
```

### For Employers/Verifiers

#### Verify Credential Authenticity 🔍

```clarity
(verify-credential-authenticity 
  u1                                           ;; credential ID
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKQBMS0S   ;; expected recipient
  "Bachelor of Science"                        ;; expected type
)
```

#### Get Credential Details 📄

```clarity
(get-credential u1)
```

#### Verify Credential Hash 🔐

```clarity
(verify-credential-hash u1 0x1234567890abcdef...)
```

## 🔧 Available Functions

### Public Functions

| Function | Description | Access |
|----------|-------------|--------|
| `register-institution` | Register a new institution | Owner only |
| `authorize-institution` | Authorize/deauthorize institution | Owner only |
| `issue-credential` | Issue a new credential | Authorized institutions |
| `revoke-credential` | Revoke an existing credential | Issuing institution |
| `verify-credential-hash` | Verify credential hash | Public |

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-credential` | Get credential details |
| `get-institution` | Get institution details |
| `get-institution-by-principal` | Get institution by principal |
| `is-credential-valid` | Check if credential is valid |
| `verify-credential-authenticity` | Verify credential authenticity |
| `get-recipient-credential-count` | Get recipient's credential count |
| `get-recipient-credential-by-index` | Get recipient's credential by index |

## 📊 Data Structure

### Credential Structure
```clarity
{
  recipient: principal,
  institution-id: uint,
  credential-type: string,
  credential-hash: buff,
  metadata: string,
  issued-at: uint,
  revoked: bool,
  revoked-at: optional uint
}
```

### Institution Structure
```clarity
{
  name: string,
  principal: principal,
  authorized: bool,
  created-at: uint
}
```

## 🛡️ Security Features

- **Owner-only functions**: Critical operations restricted to contract owner
- **Institution authorization**: Only authorized institutions can issue credentials
- **Immutable records**: Credentials cannot be modified after issuance
- **Revocation system**: Institutions can revoke credentials when necessary
- **Hash verification**: Cryptographic verification of credential integrity

## 📝 Error Codes

| Code | Description |
|------|-------------|
| u100 | Owner only operation |
| u101 | Resource not found |
| u102 | Resource already exists |
| u103 | Unauthorized operation |
| u104 | Invalid credential |
| u105 | Credential already revoked |
| u106 | Institution not authorized |

## 🧪 Testing

Run the test suite with:

```bash
clarinet test
```

## 📄 License

This project is open source and available under the MIT License.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

*Built with ❤️ on Stacks blockchain for a more transparent and trustworthy credential verification system.*
