# Employee Management System — AWS Multi-Tier Deployment

![Python](https://img.shields.io/badge/Python-3.x-blue?style=flat-square)
![Flask](https://img.shields.io/badge/Flask-3.0-lightgrey?style=flat-square)
![MySQL](https://img.shields.io/badge/MySQL-8.0-orange?style=flat-square)
![AWS](https://img.shields.io/badge/AWS-EC2%20%7C%20RDS%20%7C%20ELB%20%7C%20ASG-yellow?style=flat-square)

A full-stack Employee Management System built with **Python Flask + MySQL**, deployed on **AWS** using EC2, RDS, Auto Scaling, and Load Balancer.

> Built as part of the Intellipaat AWS Solutions Architect Training — Project 2: Multi-Tier Website

---

## Architecture

```
Users → Load Balancer (ELB)
             ↓
    Auto Scaling Group (min 2)
     ┌────────────────────┐
     │  EC2 #1 (Flask)    │
     │  EC2 #2 (Flask)    │
     └────────────────────┘
             ↓
       RDS MySQL (intel DB)
```

---

## Features

- **View** all employees in a searchable dashboard
- **Add** new employee (name, email, department, position, salary, join date)
- **Edit** employee details
- **Delete** employee with confirmation
- **Live stats** — total employees, department count, average salary
- **Search** by name, department or position

---

## Tech Stack

| Layer      | Technology              |
|------------|-------------------------|
| Backend    | Python 3, Flask 3.0     |
| Database   | MySQL 8 (AWS RDS)       |
| Server     | Gunicorn (production)   |
| Hosting    | AWS EC2 (Amazon Linux)  |
| Scaling    | AWS Auto Scaling Group  |
| Traffic    | AWS Elastic Load Balancer |

---

## Project Structure

```
ems/
├── app.py                  # Flask app — all routes & DB logic
├── requirements.txt        # Python dependencies
├── .gitignore
├── templates/
│   ├── base.html           # Shared layout & navbar
│   ├── index.html          # Employee dashboard
│   ├── add.html            # Add employee form
│   └── edit.html           # Edit employee form
└── deploy/
    ├── userdata.sh         # EC2 bootstrap script (User Data)
    └── setup_db.sql        # RDS database + table setup
```

---

## Local Setup (Test before deploying)

### 1. Clone the repo
```bash
git clone https://github.com/YOUR_USERNAME/ems-aws.git
cd ems-aws
```

### 2. Create virtual environment
```bash
python3 -m venv venv
source venv/bin/activate
```

### 3. Install dependencies
```bash
pip install -r requirements.txt
```

### 4. Set environment variables
```bash
export DB_HOST=localhost        # Change to RDS endpoint on AWS
export DB_USER=intel
export DB_PASSWORD=intel123
export DB_NAME=intel
```

### 5. Set up local MySQL
```bash
mysql -u root -p < deploy/setup_db.sql
```

### 6. Run the app
```bash
python app.py
```
Visit: http://localhost:5000

---

## AWS Deployment Guide

### Step 1 — Create RDS Instance
1. Go to **AWS Console → RDS → Create Database**
2. Engine: **MySQL 8**
3. DB instance: `db.t2.micro` (free tier)
4. Master username: `intel`
5. Master password: `intel123`
6. DB name: `intel`
7. Note down the **RDS endpoint URL**

### Step 2 — Setup DB on RDS
```bash
mysql -h YOUR_RDS_ENDPOINT -u intel -pintel123 < deploy/setup_db.sql
```

### Step 3 — Launch EC2 Instance
1. Go to **EC2 → Launch Instance**
2. AMI: **Amazon Linux 2**
3. Instance type: `t2.micro`
4. In **Advanced Details → User Data**, paste contents of `deploy/userdata.sh`
5. Replace `your-rds-endpoint.rds.amazonaws.com` with your actual RDS endpoint

### Step 4 — Security Groups
**EC2 Security Group — Inbound rules:**
| Type  | Port | Source    |
|-------|------|-----------|
| HTTP  | 80   | 0.0.0.0/0 |
| SSH   | 22   | Your IP   |

**RDS Security Group — Inbound rules:**
| Type         | Port | Source           |
|--------------|------|------------------|
| MySQL/Aurora | 3306 | EC2 Security Group |

### Step 5 — Create AMI & Auto Scaling
1. EC2 → Actions → **Create Image** (AMI)
2. Go to **Auto Scaling Groups → Create**
3. Use the AMI as Launch Template
4. Min: `2`, Desired: `2`, Max: `4`

### Step 6 — Create Load Balancer
1. Go to **EC2 → Load Balancers → Create**
2. Type: **Application Load Balancer**
3. Listener: Port `80`
4. Target Group: your EC2 instances
5. Attach to Auto Scaling Group

---

## Environment Variables

| Variable      | Description              | Example                              |
|---------------|--------------------------|--------------------------------------|
| `DB_HOST`     | RDS endpoint             | `intel.xyz.us-east-1.rds.amazonaws.com` |
| `DB_USER`     | Database username        | `intel`                              |
| `DB_PASSWORD` | Database password        | `intel123`                           |
| `DB_NAME`     | Database name            | `intel`                              |

---

## Screenshots

> Add screenshots of your running app here after deployment

- Dashboard view
- Add employee form
- AWS Console — EC2 instances
- AWS Console — RDS instance
- AWS Console — Load Balancer

---

## Skills Demonstrated

- AWS EC2 instance launch and configuration
- AWS RDS MySQL setup and connection
- AWS Elastic Load Balancer configuration
- AWS Auto Scaling Group (min 2 instances)
- Security Group configuration
- Python Flask web application
- MySQL database design and CRUD operations
- Gunicorn production server deployment
- Environment variable based config management

---

## Author

**Your Name**
- GitHub: [@YOUR_USERNAME](https://github.com/YOUR_USERNAME)
- LinkedIn: [Your LinkedIn](https://linkedin.com/in/YOUR_PROFILE)

---

*Part of Intellipaat AWS Solutions Architect Training*
