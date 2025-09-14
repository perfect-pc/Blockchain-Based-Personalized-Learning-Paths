# Blockchain-Based Personalized Learning Paths

A revolutionary educational platform that leverages blockchain technology to create adaptive, personalized learning experiences. Built on the Stacks blockchain using Clarity smart contracts, this system ensures transparent, immutable, and verifiable learning assessments while providing individualized educational pathways.

## 🎯 Vision

Transform education through blockchain-powered personalization, creating learning experiences that adapt to individual needs, learning styles, and competency levels while maintaining transparent and verifiable progress records.

## 🚀 Current Implementation

### Learning Assessment Smart Contract (v1.0)

Our first feature implementation focuses on comprehensive learning assessment capabilities:

#### Core Features
- **Learner Registration**: Decentralized learner profile management
- **Multi-Dimensional Assessment**: Cognitive and skill-based evaluation system
- **Competency Tracking**: Progressive skill development monitoring (1-5 proficiency scale)
- **Learning Style Identification**: VARK model implementation (Visual, Auditory, Reading, Kinesthetic)
- **Assessment Types**: Support for formative, summative, and diagnostic evaluations
- **Immutable Records**: Blockchain-verified assessment history

#### Smart Contract Functions

**Public Functions:**
- `register-learner`: Register new learners with profile creation
- `submit-assessment`: Record comprehensive assessment results
- `submit-learning-style-assessment`: Determine and record learning preferences

**Read-Only Functions:**
- `get-learner`: Retrieve learner profile and statistics
- `get-assessment`: Access specific assessment details
- `get-competency-level`: Check individual competency progression
- `get-learning-style`: View learning style assessment results
- `get-learner-stats`: Comprehensive learner analytics

## 🏗️ Architecture

### Blockchain Layer (Stacks)
- **Smart Contract**: `learning-assessment.clar`
- **Network**: Stacks Mainnet/Testnet
- **Language**: Clarity
- **Features**: Immutable data storage, transparent operations, decentralized governance

### Frontend Layer (Next.js)
- **Framework**: Next.js 14 with App Router
- **Styling**: Tailwind CSS with shadcn/ui components
- **Language**: TypeScript
- **Features**: Responsive design, dark mode support, modern UI/UX

### Data Models

#### Learner Profile
```clarity
{
  name: string-ascii,
  learning-style: string-ascii,
  registration-block: uint,
  total-assessments: uint,
  average-score: uint
}
