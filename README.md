# Database Systems Coursework

## Overview
This repository contains a collection of database projects, SQL scripts, and schema designs developed for the **Database Systems II** university course. The projects cover various domains including a **Scooter Rental System**, **Jewelry Store**, **Cinema Management**, and **Bookstore**, demonstrating proficiency in SQL, database design, and stored procedures.

## Repository Structure & File Guide

Below is an overview of the files and the problems they solve:

### Root Directory
| File | Description |
|------|-------------|
| `aaim2111.graphml` | **Scooter Rental System Schema**: An Entity-Relationship Diagram (ERD) created in yEd. Visualizes the relationships between Users, Scooters, Rides, Payments, and Warehouses. |

### Labs

#### Lab 2: Jewelry Store
| File | Description |
|------|-------------|
| `lab2/aaim2111_lab2_2.sql` | **Jewelry Database**: Creates tables for a jewelry store (`Ekszerek`, `Anyagok`, `Gyartok`) involving constraints, foreign keys, and basic inventory tracking. |

#### Lab 3: Scooter Rental System
| File | Description |
|------|-------------|
| `lab3/aaim2111_sajat2.sql` | **Scooter Implementation**: The SQL implementation of the Scooter Rental System schema (corresponding to the GraphML file). Handles rentals, scooter availability, and charging status. |

#### Lab 4: AdventureWorks Analysis
| File | Description |
|------|-------------|
| `lab4/aaim2111_lab4_2.sql` | **Advanced Queries**: Complex SQL queries and analysis performed on the standard `AdventureWorks2019` dataset. |

#### Lab 5: SQL Group Exercises
| File | Description |
|------|-------------|
| `lab5/aaim2111_lab5_2.sql` | **General Exercises**: Database manipulation tasks focusing on data integrity and complex joins. |

#### Lab 6: Cinema Management
| File | Description |
|------|-------------|
| `lab6/aaim2111_lab6_2.sql` | **Cinema Database (`Mozi`)**: Manages film screenings (`Vetites`), payments, and movie details, including schema updates for revenue tracking. |

## Technologies Used
- **SQL Server (T-SQL)**: Core language for all scripts.
- **yEd Graph Editor**: Used for creating the `.graphml` database diagrams.
- **HTML/XML**: Underlying format for GraphML.

## Getting Started
To run any of the scripts:
1. Open **SQL Server Management Studio (SSMS)**.
2. Connect to your local SQL Server instance.
3. Open the desired `.sql` file.
4. Execute the script (F5). *Note: Ensure you check the `USE [DatabaseName]` statements to avoid overwriting existing databases.*

## License & Academic Integrity
This project is a collection of coursework assignments for a university Graph Theory course.

**Strictly No Plagiarism:**

- This code is provided for educational and portfolio purposes only.
- Current students strictly cannot use this code for their own assignments. Plagiarism is a serious academic offense.
- You may view and learn from the implementations, but copying or submitting this code as your own work is strictly prohibited.
- This repository is open-access for visibility, but no license for commercial use or modification is granted.