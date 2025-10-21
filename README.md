 EduFund  Decentralized Education Funding Platform

EduFund is a blockchainbased smart contract platform that enables communities to pool resources and collectively sponsor students' education. Using Clarity smart contracts on the Stacks blockchain, EduFund manages sponsorships with transparent, automated repayment terms.

 Features

 Community Pools: Create and manage education funding pools with transparent governance
 Student Registration: Students can register with their educational goals and funding targets
 Smart Sponsorships: Automated sponsorship agreements with predefined repayment schedules
 Repayment Management: Track and manage monthly repayments with onchain verification
 Transparent Tracking: All contributions, sponsorships, and repayments are recorded onchain
 Pool Management: Pool creators can activate or close pools as needed

 Contract Overview

 Core Functions

 Pool Management
 createpool(name, description)  Create a new community funding pool
 closepool(poolid)  Close an active pool (creator only)
 getpool(poolid)  Retrieve pool details and statistics

 Contributions
 contributetopool(poolid, amount)  Contribute STX to a community pool
 getcontribution(contributor, poolid)  View contribution history

 Student Management
 registerstudent(name, fieldofstudy, targetamount)  Register as a student seeking funding
 getstudent(studentid)  Retrieve student profile and funding status

 Sponsorships
 sponsorstudent(poolid, studentid, amount, repaymentmonths)  Sponsor a student from pool funds
 getsponsorship(sponsorshipid)  View sponsorship agreement details

 Repayments
 makerepayment(sponsorshipid, month, amount)  Submit monthly repayment
 getrepaymentschedule(sponsorshipid, month)  View repayment schedule for a specific month

 Data Structures

 Communities
Stores pool information including creator, name, total pooled amount, and active status.

 Students
Maintains student profiles with registration details, funding targets, and received amounts.

 Sponsorships
Records sponsorship agreements linking pools to students with repayment terms.

 Contributions
Tracks individual contributions to pools for transparency and accountability.

 Repayment Schedule
Manages monthly repayment tracking with due dates and payment status.

 Error Codes

 u100  Unauthorized action
 u101  Invalid amount (must be greater than 0)
 u102  Pool not found
 u103  Student not found
 u104  Insufficient balance in pool
 u105  Sponsorship not found
 u106  Invalid repayment terms
 u107  Repayment already completed
 u108  Pool is closed

 Usage Flow

1. Create a Pool: Community organizers create a funding pool
2. Contribute: Community members contribute STX to the pool
3. Register Students: Students register with their educational goals
4. Sponsor: Pool managers sponsor students from pooled funds
5. Repay: Students make monthly repayments according to the schedule
6. Track: All parties can view transparent onchain records

 Technical Details

 Blockchain: Stacks (STX)
 Language: Clarity
 Token: STX (Stacks native token)
 Repayment Tracking: Monthly schedule with automated tracking
 Security: Onchain verification and transparent recordkeeping

 Testing
Run clarinet check to verify the contract passes all validation checks without errors or warnings.


Licensed under MIT 
