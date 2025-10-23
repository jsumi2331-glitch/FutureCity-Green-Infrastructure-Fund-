# 🌆 FutureCity Green Infrastructure Fund

A comprehensive blockchain-based platform for sustainable urban development. Fund green infrastructure projects, track environmental impact, and build climate-resilient cities through transparent governance and community investment.

## 🌱 Features

- **👥 Multi-Stakeholder Ecosystem**: Developers, Investors, Government, and Community members with role-based access
- **🏗️ Green Project Management**: Create and manage sustainable infrastructure projects with impact tracking
- **💰 Democratic Funding**: Community-driven proposal voting with transparent fund allocation
- **🌍 Environmental Impact Tracking**: Carbon reduction, energy efficiency, and biodiversity metrics
- **📊 Investment Platform**: Direct project investment with returns and impact commitments
- **🏅 Green Certifications**: Issue and verify environmental sustainability certificates
- **📈 Reputation System**: Build trust through verified environmental contributions
- **📋 Impact Reporting**: Comprehensive environmental and community benefit reporting

## 🏭 How It Works

### Platform Participation
1. **💳 Stakeholder Registration**: Pay 20,000 µSTX to join with role and expertise specification
2. **📍 Location & Expertise**: Provide geographic focus and environmental specialty areas
3. **⭐ Reputation Building**: Start with 100 reputation points
4. **🎯 Role-based Activities**: Engage based on your sustainability expertise

### Green Project Lifecycle
- **🌱 Project Creation**: Developers propose sustainable infrastructure projects
- **💰 Funding Proposals**: Request community funding with environmental urgency ratings
- **🗳️ Democratic Voting**: 1440-block voting period for funding decisions
- **⚡ Automatic Execution**: Approved projects receive immediate funding
- **📈 Progress Tracking**: Monitor project development and environmental outcomes

### Impact & Investment
- **📊 Impact Reporting**: Submit comprehensive environmental impact assessments
- **✅ Community Verification**: Stakeholder verification of environmental claims
- **💸 Direct Investment**: Individual project investments with return expectations
- **🏅 Green Certifications**: Issue sustainability certificates for verified projects

## 🔧 Contract Functions

### Stakeholder Management

#### `register-stakeholder`
Join the FutureCity Green Infrastructure platform.
```clarity
(register-stakeholder name stakeholder-type location expertise-area)
```
- **name**: Stakeholder's name (max 256 chars)
- **stakeholder-type**: Role - "developer", "investor", "government", "community"
- **location**: Geographic focus area (max 128 chars)
- **expertise-area**: Environmental specialty (max 128 chars)
- **registration-fee**: 20,000 µSTX required
- **initial-reputation**: 100 points

### Green Project Operations

#### `create-green-project`
Propose sustainable infrastructure projects.
```clarity
(create-green-project title description project-type location estimated-cost target-funding environmental-category expected-impact completion-deadline-blocks)
```
- **title**: Project title (max 256 chars)
- **description**: Project details and sustainability focus (max 512 chars)
- **project-type**: Type of green infrastructure (max 64 chars)
- **location**: Project location (max 128 chars)
- **estimated-cost**: Total project cost in µSTX
- **target-funding**: Funding goal amount
- **environmental-category**: Environmental focus area (max 64 chars)
- **expected-impact**: Environmental impact score (0-100 scale)
- **completion-deadline-blocks**: Project completion timeline

#### `contribute-to-fund`
Contribute to the green infrastructure fund.
```clarity
(contribute-to-fund amount)
```
- **amount**: Contribution amount in µSTX
- Increases stakeholder reputation (amount/1000)
- Builds platform treasury for project funding

### Democratic Funding System

#### `create-funding-proposal`
Submit funding requests for green projects.
```clarity
(create-funding-proposal project-id title description amount-requested environmental-urgency)
```
- **project-id**: Target green infrastructure project
- **title**: Funding proposal title (max 256 chars)
- **description**: Funding justification (max 512 chars)
- **amount-requested**: Minimum 500,000 µSTX
- **environmental-urgency**: Urgency rating (1-10 scale)
- **voting-duration**: 1440 blocks (~10 days)

#### `vote-on-proposal`
Vote on funding proposals (stakeholders only).
```clarity
(vote-on-proposal proposal-id vote-for)
```
- **proposal-id**: Proposal to vote on
- **vote-for**: true for yes, false for no
- **one-vote-limit**: One vote per stakeholder per proposal

#### `execute-funding-proposal`
Execute approved funding proposals.
```clarity
(execute-funding-proposal proposal-id)
```
- Automatically transfers funds if approved (yes > no votes)
- Updates project status to "funded"
- Awards reputation to successful proposers

### Investment & Returns

#### `invest-in-project`
Direct investment in funded green projects.
```clarity
(invest-in-project project-id amount expected-returns)
```
- **project-id**: Target project for investment
- **amount**: Investment amount in µSTX
- **expected-returns**: Return expectations
- Only available for "funded" projects
- Increases project funding and investor reputation

### Environmental Impact Tracking

#### `submit-impact-report`
Submit comprehensive environmental impact assessments.
```clarity
(submit-impact-report project-id report-type environmental-metrics carbon-reduction energy-efficiency biodiversity-score community-benefit)
```
- **project-id**: Project being reported on
- **report-type**: Type of impact report (max 64 chars)
- **environmental-metrics**: Detailed metrics description (max 512 chars)
- **carbon-reduction**: CO2 reduction score (0-100 scale)
- **energy-efficiency**: Energy efficiency improvement (0-100 scale)
- **biodiversity-score**: Biodiversity impact rating (0-100 scale)
- **community-benefit**: Community benefit assessment (0-100 scale)

#### `verify-impact-report`
Verify environmental impact claims (community verification).
```clarity
(verify-impact-report report-id)
```
- **report-id**: Impact report to verify
- Calculates total impact score from all metrics
- Updates project's verified environmental impact
- Awards reputation to verifiers (+15 points)

### Project Management

#### `complete-project`
Mark projects as completed (project developers only).
```clarity
(complete-project project-id)
```
- **project-id**: Project to complete
- Awards significant reputation bonus (+30 points)
- Updates stakeholder environmental impact score

#### `issue-green-certification`
Issue environmental sustainability certificates.
```clarity
(issue-green-certification project-id certification-type certification-level validity-blocks)
```
- **project-id**: Project to certify
- **certification-type**: Type of green certification (max 128 chars)
- **certification-level**: Certification level (1-10 scale)
- **validity-blocks**: Certificate validity period

### Query Functions

#### `get-stakeholder`
Retrieve stakeholder profile and environmental impact history.

#### `get-green-project`
Get detailed project information and funding status.

#### `get-funding-proposal`
View funding proposal details and voting results.

#### `get-impact-report`
Access environmental impact reports and verification status.

#### `get-fund-stats`
Get comprehensive platform metrics and treasury status.

#### `calculate-environmental-impact`
Calculate total environmental impact for a project.

#### `get-project-funding-status`
Check project funding progress and completion percentage.

## 🛠️ Usage Examples

### Register as Green Developer
```bash
clarinet console
(contract-call? .futurecity-green-fund register-stakeholder 
  "EcoUrban Solutions" 
  "developer" 
  "San Francisco, CA" 
  "Sustainable Building Design")
```

### Create Green Infrastructure Project
```bash
(contract-call? .futurecity-green-fund create-green-project 
  "Solar-Powered Community Center" 
  "Net-zero energy community center with rooftop solar, green roof, and rainwater harvesting systems" 
  "Solar Infrastructure" 
  "Downtown District" 
  u2000000 
  u1500000 
  "Renewable Energy" 
  u85 
  u4320)
```

### Contribute to Green Fund
```bash
(contract-call? .futurecity-green-fund contribute-to-fund u100000)
```

### Create Funding Proposal
```bash
(contract-call? .futurecity-green-fund create-funding-proposal 
  u1 
  "Phase 1: Solar Array Installation" 
  "Initial funding for 100kW solar panel installation and electrical infrastructure" 
  u750000 
  u8)
```

### Vote on Funding
```bash
(contract-call? .futurecity-green-fund vote-on-proposal u1 true)
```

### Execute Approved Proposal
```bash
(contract-call? .futurecity-green-fund execute-funding-proposal u1)
```

### Invest in Green Project
```bash
(contract-call? .futurecity-green-fund invest-in-project 
  u1 
  u50000 
  u15)
```

### Submit Environmental Impact Report
```bash
(contract-call? .futurecity-green-fund submit-impact-report 
  u1 
  "Annual Impact Assessment" 
  "Solar generation: 150MWh/year, CO2 reduction: 75 tons/year, Community events: 200+ annually" 
  u78 
  u92 
  u65 
  u88)
```

### Verify Impact Report
```bash
(contract-call? .futurecity-green-fund verify-impact-report u1)
```

### Issue Green Certification
```bash
(contract-call? .futurecity-green-fund issue-green-certification 
  u1 
  "LEED Platinum Equivalent" 
  u9 
  u26280)
```

### Check Project Status
```bash
(contract-call? .futurecity-green-fund get-project-funding-status u1)
```

## 🔧 Development Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js (for testing)

### Installation
```bash
git clone <repository>
cd FutureCity-Green-Infrastructure-Fund-
clarinet check
```

### Testing
```bash
npm install
npm test
```

## 📖 Contract Details

- **Contract Name**: `futurecity-green-fund`
- **Network**: Stacks Blockchain
- **Language**: Clarity
- **Lines of Code**: 477
- **Registration Fee**: 20,000 µSTX
- **Min Funding**: 500,000 µSTX
- **Voting Period**: 1440 blocks (~10 days)
- **Initial Reputation**: 100 points
- **Impact Scales**: 0-100 (100 = maximum positive impact)
- **Urgency Scale**: 1-10 (10 = critical environmental priority)

## 🛡️ Security Features

- ✅ Stakeholder verification for all critical functions
- ✅ One-time registration per stakeholder
- ✅ Project developer authorization (only developers can complete their projects)
- ✅ Impact score validation (0-100 scale enforcement)
- ✅ Funding proposal amount validation (minimum 500,000 µSTX)
- ✅ Voting period enforcement
- ✅ One vote per stakeholder per proposal
- ✅ Investment restrictions (only funded projects)
- ✅ Environmental urgency validation (1-10 scale)
- ✅ Admin controls for stakeholder deactivation

## 💰 Economics & Governance

### Platform Revenue Sources
1. **Registration Fees**: 20,000 µSTX per new stakeholder
2. **Fund Contributions**: Community contributions to green infrastructure treasury
3. **Investment Activity**: Direct project investments from stakeholders
4. **Environmental Impact**: Measurable sustainability outcomes

### Green Infrastructure Economics
- **Project Funding**: Direct STX funding for verified green infrastructure projects
- **Impact-Based Evaluation**: Funding decisions based on environmental impact potential
- **Community Investment**: Direct stakeholder investment in specific projects
- **Returns Integration**: Financial returns tied to environmental and social outcomes

### Reputation System
- **Base Score**: 100 points for new stakeholders
- **Contribution Bonus**: Points for fund contributions (amount/1000)
- **Investment Bonus**: Points for project investments (amount/2000)
- **Proposal Bonus**: +20 points for successful funding proposals
- **Verification Bonus**: +15 points for impact report verification
- **Completion Bonus**: +30 points for project completion
- **Environmental Impact**: Points for verified environmental contributions

## 🌆 Green Infrastructure Use Cases

### Renewable Energy Projects
- **☀️ Solar Installations**: Community solar arrays and distributed generation
- **💨 Wind Power**: Urban wind turbines and clean energy infrastructure
- **⚡ Energy Storage**: Battery systems and grid stabilization projects
- **🔌 Smart Grids**: Intelligent energy distribution and efficiency systems

### Sustainable Transportation
- **🚇 Electric Transit**: Electric bus systems and charging infrastructure
- **🚲 Bike Infrastructure**: Protected bike lanes and sharing systems
- **🚗 EV Charging**: Public electric vehicle charging networks
- **🚶 Pedestrian Infrastructure**: Walkable streets and accessibility improvements

### Water & Waste Management
- **💧 Water Systems**: Rainwater harvesting and greywater recycling
- **🌊 Flood Management**: Green infrastructure for stormwater management
- **♾️ Waste Reduction**: Recycling facilities and circular economy projects
- **🌿 Water Treatment**: Natural wastewater treatment systems

### Green Buildings & Spaces
- **🏢 Sustainable Buildings**: LEED-certified and net-zero construction
- **🌳 Urban Forests**: Tree planting and urban canopy expansion
- **🏞️ Parks & Recreation**: Community green spaces and biodiversity corridors
- **🌾 Green Roofs**: Living roofs and urban agriculture systems

### Stakeholder Categories
- **🏗️ Developers**: Green infrastructure project creators and managers
- **💰 Investors**: Impact investors and sustainability-focused funders
- **🏛️ Government**: Municipal agencies and policy makers
- **👥 Community**: Residents, activists, and environmental organizations

## 📊 Platform Analytics

Track key sustainability impact metrics:
- Total registered stakeholders by role and geographic distribution
- Green infrastructure projects by category and environmental impact
- Funding proposals success rates and amounts distributed
- Environmental impact achievements and verification rates
- Investment activity and return expectations
- Carbon reduction, energy efficiency, and biodiversity improvements
- Community benefit measurements and stakeholder engagement

## 🌟 Impact & Outcomes

### Environmental Benefits
- **Climate Action**: Direct measurement of carbon reduction and emissions avoidance
- **Energy Transition**: Renewable energy deployment and efficiency improvements
- **Biodiversity Protection**: Urban ecosystem restoration and species habitat creation
- **Resource Conservation**: Water conservation and waste reduction initiatives

### Economic Benefits
- **Green Jobs**: Employment creation in sustainable infrastructure sectors
- **Energy Savings**: Reduced energy costs through efficiency and renewable systems
- **Property Values**: Increased real estate values from green infrastructure
- **Economic Resilience**: Climate adaptation and disaster risk reduction

### Social Impact
- **Community Health**: Improved air quality and public health outcomes
- **Environmental Justice**: Equitable access to green infrastructure benefits
- **Education**: Increased environmental awareness and sustainability literacy
- **Community Building**: Collaborative governance and stakeholder engagement

## 🚀 Future Enhancements

- **🌐 Global Network**: Connect green infrastructure funds worldwide
- **📱 Mobile Application**: Stakeholder and community mobile interfaces
- **🛠️ IoT Integration**: Real-time environmental monitoring and reporting
- **🤖 AI Impact Modeling**: Machine learning for environmental impact prediction
- **🔗 Carbon Markets**: Integration with carbon credit trading platforms
- **🏢 Municipal Integration**: Direct integration with city planning systems
- **📊 Advanced Analytics**: Comprehensive sustainability dashboards and reporting

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests: `clarinet check`
5. Submit a pull request

## 📄 License

This project is open source. See LICENSE file for details.

## 🆘 Support

For questions or assistance:
- Create an issue on GitHub
- Join our sustainability community
- Contact platform administrators
- Green infrastructure helpdesk

---

*Building sustainable cities through blockchain-powered green infrastructure* 🌆🌱
