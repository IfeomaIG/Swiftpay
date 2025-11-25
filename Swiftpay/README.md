# Swiftpay

**Seamless payment infrastructure on Stacks blockchain**

Swiftpay is a decentralized payment protocol that enables efficient, secure payment operations using Bitcoin-backed smart contracts. Place orders, confirm payments, and maintain transparent transaction histories—all with the reliability and speed of the Stacks blockchain.

## 🚀 Features

- **Place Orders**: Create payment orders with amounts, descriptions, and timeout periods
- **Bitcoin Security**: Built on Stacks Layer 2 with Bitcoin's security guarantees
- **Instant Confirmation**: Fast payment processing with smart contract automation
- **Payer Assignment**: Optional payer specification for directed payments
- **Order Tracking**: Monitor active, confirmed, and nullified orders in real-time
- **Timeout Management**: Automatic enforcement with modification capabilities
- **Nullify Support**: Beneficiaries can nullify outstanding orders as needed

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development toolkit
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for blockchain operations

## 🛠️ Installation

```bash
# Clone the repository
git clone https://github.com/IfeomaIG/swiftpay.git
cd swiftpay

# Verify Clarinet installation
clarinet --version
```

## 🧪 Testing

```bash
# Run test suite
clarinet test

# Validate contract syntax
clarinet check

# Launch interactive console
clarinet console
```

## 📝 Smart Contract Functions

### Public Functions

#### `place-order`
Place a new payment order with specified parameters.

```clarity
(contract-call? .swiftpay place-order 
  u8000000  ;; amount in microSTX (8 STX = 8,000,000 microSTX)
  "Monthly subscription - Premium tier"  ;; description
  u3000  ;; timeout (block height)
  (some 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM))  ;; optional payer
```

#### `confirm-order`
Confirm an active order by transferring STX to the beneficiary.

```clarity
(contract-call? .swiftpay confirm-order u1)  ;; order-id
```

#### `nullify-order`
Nullify an active order (beneficiary only).

```clarity
(contract-call? .swiftpay nullify-order u1)  ;; order-id
```

#### `modify-timeout`
Modify the timeout period of an active order (beneficiary only).

```clarity
(contract-call? .swiftpay modify-timeout u1 u3500)  ;; order-id, new-timeout
```

### Read-Only Functions

#### `retrieve-order`
Retrieve complete order information by ID.

```clarity
(contract-call? .swiftpay retrieve-order u1)
```

#### `is-confirmed`
Check confirmation status of an order.

```clarity
(contract-call? .swiftpay is-confirmed u1)
```

#### `is-timed-out`
Verify if an order has exceeded its timeout period.

```clarity
(contract-call? .swiftpay is-timed-out u1)
```

## 🏗️ Architecture

Swiftpay is structured around three core layers:

1. **Smart Contract Core** (`swiftpay.clar`) - On-chain payment logic and state management
2. **Web Interface** (Coming Soon) - User-friendly dashboard for order management
3. **Backend Services** (Coming Soon) - Notification system and analytics platform

### Data Model

Each payment order contains:
- Beneficiary address (principal)
- Optional payer address (principal)
- Amount in microSTX (uint)
- Order description (string)
- State (active/confirmed/nullified)
- Creation timestamp
- Timeout period
- Confirmation details (timestamp, confirmer)

## 🌐 Deployment

### Testnet Deployment

```bash
# Generate testnet deployment configuration
clarinet deployments generate --testnet

# Deploy to testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Generate mainnet deployment configuration
clarinet deployments generate --mainnet

# Deploy to mainnet (ensure sufficient STX balance)
clarinet deployments apply --mainnet
```

## 💡 Use Cases

- **Subscription Services**: Manage recurring payment orders for subscriptions
- **E-commerce**: Process customer orders with blockchain verification
- **Service Payments**: Accept payments for services rendered
- **Marketplace Transactions**: Facilitate buyer-seller payment flows
- **Cross-Border Payments**: Enable international transfers without intermediaries
- **Freelance Work**: Receive payments for completed projects
- **Digital Products**: Sell software, content, or digital goods
- **Crowdfunding**: Accept contributions with transparent tracking

## 🔐 Security

- Smart contract automation eliminates payment intermediaries
- Atomic STX transfers ensure secure fund movement
- Authorization controls restrict order modifications
- Timeout enforcement prevents processing of expired orders
- Immutable blockchain audit trail for all transactions
- Non-custodial architecture—direct peer-to-peer transfers

## 🗺️ Roadmap

- [x] Core smart contract implementation
- [ ] Modern web dashboard for order management
- [ ] Real-time notifications for payment events
- [ ] Payment gateway integration
- [ ] Multi-currency display and conversion
- [ ] sBTC integration for native Bitcoin payments
- [ ] Mobile applications (iOS and Android)
- [ ] API for e-commerce platform integrations
- [ ] Recurring order automation
- [ ] Advanced analytics and reporting dashboard
- [ ] Bulk order creation
- [ ] Partial payment support
- [ ] Multi-signature order approval
- [ ] Payment splitting functionality
