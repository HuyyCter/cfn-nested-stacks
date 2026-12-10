**AWS HANDS-ON PROJECT**

**Student Guide & Evaluation Rubric**

*AWS Academy Learner Lab · Teams of up to 2 students · 4 weeks*

| Field | Fill in |
| :---- | :---- |
| **Course / Class** |  |
| **Project No. & Title** |  |
| **Student 1 (Name – ID)** |  |
| **Student 2 (Name – ID)** |  |
| **Instructor** |  |
| **Start date – Due date** |  |

*How to use this document: read Sections 1–4 before you start, use Section 5 (rubric) to check your work every week, prepare for Section 6 (authorship check) throughout the project, and complete the checklist in Section 7 before submitting.*

# **1\. Purpose of the Project**

Each project lets you design, build, secure, monitor and operate a real system on Amazon Web Services. You will be evaluated on two things:

* **The quality of the work you deliver** – scored with the rubric in Section 5 (100 points).

* **Proof that you did the work yourself and understand it** – checked with a short oral authorship check (Section 6). This check does not give points; it confirms that your project score can be accepted.

The detailed goal, expected products and specific requirements of your project are in the project list (file De\_tai\_thuc\_hanh\_AWS.xlsx). The expected products listed there are the minimum scope you must deliver.

# **2\. Project Rules**

## **2.1 Team and workload**

* **Team size:** 1 or 2 students. Each student must be able to explain the whole project, not only their own part.

* **Duration:** 4 weeks from the start date.

* **Workload:** each student works at least 8 hours per week (at least 32 hours per student, 64 hours for a 2-student team). Record your hours in the weekly worklog (Appendix A).

* **Contribution:** split the work fairly and record who did what. Both students must do hands-on work in the AWS account, not only documentation.

## **2.2 Use of AI / LLM tools**

You MAY use AI tools (ChatGPT, Claude, Gemini, Amazon Q Developer, …) to learn, get guidance, generate code or templates and debug errors. However:

* Everything must be actually built and run by you in the AWS Learner Lab. Text, outputs or screenshots that were not produced in your own AWS environment are not accepted.

* Declare every significant use of AI in the AI Usage Declaration (Appendix B): which part, which tool, what you asked, and how you checked the result.

* You must understand and be able to explain every line of code, every configuration and every sentence in your report, including the parts produced with AI.

* Copying work from another student/team or from the Internet without understanding and acknowledgement is not allowed.

## **2.3 AWS Learner Lab constraints (must be respected)**

| Topic | Rule |
| :---- | :---- |
| **Regions** | Use only us-east-1 and us-west-2. |
| **IAM** | You cannot create IAM users, groups or roles. Use LabRole (and LabInstanceProfile for EC2). For EKS use LabEksClusterRole. |
| **EC2 / compute** | Instance types nano → large only, On-Demand only. Max 9 running instances and 32 vCPU per Region (this includes instances started by EMR, Beanstalk, ECS, EKS). 20+ running instances \= account deleted. |
| **Storage** | EBS ≤ 100 GB, type gp2/gp3/sc1/standard. No provisioned IOPS. |
| **Other limits** | Lambda ≤ 10 concurrent executions; RDS up to medium, no Enhanced Monitoring; Redshift ra3.large, max 2 nodes; Glue ≤ 10 workers, concurrency 1; SageMaker only listed instance types, max 2 notebooks/apps; Route 53 – no domain registration; CloudTrail – no CloudWatch Logs. |
| **Budget** | If the budget runs out, the account is disabled and everything is lost. Stop/delete resources after every session (EC2, RDS, NAT Gateway, EKS/EMR clusters, SageMaker endpoints/apps, Redshift). Keep templates and code in Git so you can rebuild. |
| **Secrets** | Never commit AWS credentials, labsuser.pem/.ppk, passwords or API keys to Git or to the report. |

# **3\. Weekly Plan and Checkpoints**

At the end of each week, submit the weekly checkpoint (worklog \+ listed evidence). The instructor may review your progress or ask questions at any checkpoint.

| Week | Focus | Checkpoint deliverables (end of week) |
| :---- | :---- | :---- |
| **Week 1** | Research services, design architecture, set up foundations | • Architecture diagram v1 and list of AWS services with reasons • Git repository created; tagging plan (Project, Owner) • First resources created (e.g. VPC, S3, IAM LabRole usage) • Worklog Week 1 |
| **Week 2** | Build the core functions on AWS | • Core components deployed and working • Screenshots showing Account ID, Region, time • Code / templates committed to Git • Worklog Week 2 |
| **Week 3** | Integration, security, monitoring, automation | • Components integrated end-to-end • Security settings (SG, encryption, secrets) applied • CloudWatch metrics / alarms / dashboard • IaC or scripts to rebuild the system • Worklog Week 3 |
| **Week 4** | Testing, cost review, cleanup, report and demo | • Test results and analysis • Cost report (Cost Explorer) and cleanup evidence • Final report, demo video, AI usage declaration • Worklog Week 4 |

# **4\. Final Submission Package**

Name the submission folder **P\<ProjectNo\>\_\<StudentID1\>\_\<StudentID2\>** (e.g. P027\_21110001\_21110002). It must contain:

| \# | Item | Requirements |
| :---- | :---- | :---- |
| 1 | Final report (PDF/DOCX) | Structure below; 15–30 pages; written in your own words. |
| 2 | Architecture diagram | PNG/PDF (draw.io, Lucidchart, …) using AWS icons; must match what you deployed. |
| 3 | Source code & templates | Link to Git repository (CodeCommit, GitHub, GitLab) with README explaining how to deploy and clean up. Meaningful commit history from both students. |
| 4 | Evidence folder | Screenshots / CLI outputs per component. Account ID, Region and date/time must be visible. Do not crop or edit them. |
| 5 | Demo video | ≤ 10 minutes, both students appear/speak, shows the system running live on AWS. |
| 6 | Weekly worklogs | Appendix A template, 4 weeks, one per student or combined with names. |
| 7 | AI usage declaration | Appendix B template. |
| 8 | Cost report | Cost Explorer screenshot by service and tag \+ short analysis \+ proof of cleanup. |

## **Recommended report structure**

1. Introduction: problem, goals, scope (from the project list)

2. Architecture: diagram, chosen services and why, Learner Lab constraints considered

3. Implementation: step-by-step what you built, with evidence

4. Security: IAM (LabRole), network, encryption, secrets

5. Testing & monitoring: test scenarios, results, CloudWatch

6. Cost: cost incurred, cost optimisation, cleanup

7. Problems met & lessons learned (real errors and how you solved them)

8. Team contribution table and AI usage declaration

9. References

# **5\. Evaluation Rubric (100 points)**

Each criterion is scored at one of four levels. **Criterion score \= points × level percentage** (the instructor may choose any value inside the Insufficient band, 0–25%). Use this rubric as a weekly self-check.

| Criterion | Points | Excellent (100%) | Good (75%) | Satisfactory (50%) | Insufficient (0–25%) |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **1\. Architecture & Design** | 15 | Clear diagram that exactly matches the deployed system. Every service choice is justified against the project goals and Learner Lab limits; availability, security and cost are considered. | Accurate diagram; most choices justified; minor omissions. | Diagram exists but is incomplete or partly different from the deployment; little justification. | No diagram, or diagram unrelated to what was built. |
| **2\. Implementation on AWS** | 25 | All expected products in the project list are deployed and working on AWS (us-east-1/us-west-2), with evidence for every component. Edge cases and errors are handled. | All core products work; one minor component missing or only partly working. | Core function only partly works; several components missing; evidence incomplete. | Little or no working deployment, or no evidence that it ran in the AWS account. |
| **3\. Automation & Reproducibility** | 10 | System can be rebuilt from IaC (CloudFormation/SAM/Terraform) or scripts in Git; README is complete; clean commit history from both students. | Most resources automated or scripted; README mostly complete. | Mostly manual console work with some scripts; README thin. | No code/templates in Git, or cannot be reproduced. |
| **4\. Security & Lab Compliance** | 10 | LabRole used correctly; least-privilege security groups/policies; encryption where relevant; secrets in Secrets Manager/Parameter Store; all Learner Lab limits respected. | Good security practice with one or two weaknesses (e.g. an over-open SG) that are recognised in the report. | Several weaknesses (open ports to 0.0.0.0/0, hard-coded secrets) not addressed. | Credentials exposed in Git/report, or Lab limits violated (e.g. too many instances). |
| **5\. Testing, Monitoring & Results** | 10 | Planned test scenarios with measured results (latency, load, failover, …); CloudWatch metrics/alarms/dashboard; results analysed and discussed. | Tests and monitoring present; analysis brief. | Few tests; monitoring minimal; results stated without analysis. | No testing or monitoring evidence. |
| **6\. Cost Management & Cleanup** | 10 | Resources tagged; Cost Explorer report by service/tag; cost optimisation applied and explained; proof of stop/delete after use; budget never at risk. | Cost report and cleanup evidence present; limited optimisation. | Cost mentioned but not measured; cleanup partly shown. | No cost awareness; resources left running; budget exhausted. |
| **7\. Report & Documentation** | 10 | Well-structured, in your own words, consistent with evidence; explains problems met and lessons learned; correct references. | Clear and complete with minor gaps. | Incomplete or mostly copied tutorial-style description; weak link to own work. | Missing, or largely copied from other sources/AI without adaptation. |
| **8\. Demo Video** | 5 | ≤ 10 min; live system on AWS; both students explain clearly; shows key features and monitoring. | Shows main features; minor issues in clarity or time. | Partial demo, mostly slides or screenshots. | No demo, or demo not of the team's own system. |
| **9\. Process, Teamwork & AI Transparency** | 5 | Complete weekly worklogs (≥ 8 h/week each); fair, clearly recorded contribution; full AI usage declaration. | Worklogs complete with small gaps; AI use declared. | Worklogs incomplete or inconsistent with Git history; AI declaration vague. | No worklogs, or no AI declaration despite visible AI use. |

|  | Points |
| :---- | :---- |
| **Total project score** | **100** |

**Individual score:** both members normally receive the team score. If worklogs, Git history or the authorship check show that a member contributed substantially less than required (e.g. far below 8 hours/week), the instructor may adjust that member's score.

# **6\. Authorship Check (Oral Verification)**

After submission, every student has an individual oral check (about 15–25 minutes) to confirm that the work is really yours and that you understand it.

## **6.1 How it works**

1. The instructor randomly selects 5 items you submitted (e.g. a template, a Lambda function, a screenshot, a worklog entry, a report section).

2. For each item you get 1 question about what you did, how you did it and why.

3. You may open your own submission, AWS console and Git history to show things. You may not use AI tools, the Internet, notes prepared for the interview, or your teammate.

4. Team members are questioned separately.

## **6.2 What is (and is not) assessed**

| Assessed | NOT assessed |
| :---- | :---- |
| • Can you describe the specific things you did (names, settings, values)? • Can you explain how you built it and which problems you met? • Can you explain why your solution is the way it is? • Does your explanation match your submitted evidence? | • Whether your solution is technically correct or optimal (that is the rubric in Section 5\) • Whether you used AI (allowed if declared and understood) • Your English or presentation skills |

*Example: if your solution has a mistake and you explain exactly what you did and why, you pass this check. Honest explanation of your own work always counts.*

## **6.3 Results and consequences**

| Result | Meaning | Consequence |
| :---- | :---- | :---- |
| ✅ Verified | You clearly own and understand the work. | Project score from Section 5 stands. |
| 🟢 Likely authentic | Small gaps in some explanations. | Project score stands; feedback given. |
| 🟡 Doubtful | Important parts could not be explained or did not match the evidence. | Second interview with 5 new questions. Project score is withheld until then. |
| 🔴 Not verified | Cannot show that you did or understand the work. | Handled under the university's academic integrity procedure. |

## **6.4 How to prepare**

* Do the hands-on work yourself – the best preparation is real experience.

* Keep your worklog honest and detailed: note errors you met and how you fixed them.

* Before submitting, read every file and every line of code; make sure you can explain each setting, especially AI-generated parts.

* Learn your teammate's part well enough to explain how it connects to yours.

* Keep screenshots and templates even after deleting AWS resources – you can answer from them.

# **7\. Pre-Submission Checklist**

☐  All expected products in the project list are delivered.

☐  Architecture diagram matches what was deployed.

☐  All work was done in us-east-1 / us-west-2 using LabRole; Lab limits respected.

☐  Screenshots show Account ID, Region and date/time; not edited.

☐  Code and templates are in Git with a README (deploy \+ cleanup steps); no credentials or keys committed.

☐  Resources are tagged; Cost Explorer report included; resources stopped/deleted.

☐  Test results and CloudWatch evidence included and discussed.

☐  Demo video ≤ 10 minutes, both students participate.

☐  4 weekly worklogs complete; each student ≥ 8 hours/week.

☐  AI usage declaration completed; I can explain every AI-assisted part.

☐  Both students have read the whole report and can explain the whole system.

☐  Submission folder named P\<ProjectNo\>\_\<StudentID1\>\_\<StudentID2\>.

# **Appendix A – Weekly Worklog Template**

Week: \_\_\_\_  (from \_\_\_\_/\_\_\_\_ to \_\_\_\_/\_\_\_\_)     Student: \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_

| Date | Task performed | Hours | AWS services / resources | Evidence (link / file) | Problems & how solved |
| :---- | :---- | :---- | :---- | :---- | :---- |
| 05/10 | Created VPC with 2 public \+ 2 private subnets via CloudFormation | 3.0 | VPC, CloudFormation (stack net-dev) | evidence/w1/vpc.png; commit a1b2c3 | Stack failed: CIDR overlap → changed private subnet to 10.0.3.0/24 |
|  |  |  |  |  |  |
|  |  |  |  |  |  |
|  |  |  |  |  |  |
| **Total** |  | **≥ 8.0** |  |  |  |

*The first row is an example of the expected level of detail; replace it with your own entries.*

# **Appendix B – AI Usage Declaration**

| Part of the work | AI tool | What you asked / used it for | How you checked and adapted the result |
| :---- | :---- | :---- | :---- |
| Lambda function resize\_image.py | ChatGPT | Generate code to create thumbnails with Pillow | Tested with 20 images; fixed wrong content-type; rewrote error handling; can explain every line |
|  |  |  |  |
|  |  |  |  |
|  |  |  |  |

*The first row is an example. Write "No AI used" if that is the case.*

## **Team contribution**

| Student | Main responsibilities | Total hours (4 weeks) | Signature |
| :---- | :---- | :---- | :---- |
| Student 1: |  |  |  |
| Student 2: |  |  |  |

*We declare that this project is our own work, carried out in our AWS Learner Lab account, and that all AI assistance and external sources are acknowledged above.*