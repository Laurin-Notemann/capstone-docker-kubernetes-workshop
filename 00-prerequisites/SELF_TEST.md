# Self-Test

## Part 1: Conceptual Questions

Answer these questions to yourself. Check the answers at the bottom.

### Question 1: HTTP Basics

What HTTP method is typically used to:

1. Retrieve data from a server
2. Send new data to a server

### Question 2: Environment Variables

What is the purpose of environment variables in an application?

### Question 3: Frontend vs Backend

Explain the difference between frontend and backend in a web application.

### Question 4: Ports

Why do web servers need to listen on a specific port?

### Question 5: JSON

What does JSON stand for and why is it commonly used in web APIs?

## Part 2: Coding Exercises

### Exercise 1: Environment Variables

Navigate to `cd 00-prerequisites/01-env-vars/` and follow the README.

### Exercise 2: Basic Server

Navigate to `cd 00-prerequisites/02-basic-server/` and follow the README.

---

## Answers to Part 1

<details>
<summary>Click to reveal answers</summary>

### Answer 1

1. GET - retrieves data without modifying server state
2. POST - sends data to create new resources

### Answer 2

Environment variables store configuration outside the code. They allow the same code to behave differently in different environments (development, production) without code changes. Examples: database URLs, API keys, port numbers.

### Answer 3

- **Frontend**: Runs in the browser. Handles user interface, user interactions, and displays data. Technologies: HTML, CSS, JavaScript.
- **Backend**: Runs on a server. Handles business logic, database operations, authentication. Responds to requests from the frontend.

### Answer 4

A port is a logical endpoint for network communication. Multiple services can run on the same machine by using different ports. Web servers default to port 80 (HTTP) or 443 (HTTPS), but during development we often use ports like 3000, 8080, etc.

### Answer 5

JSON = JavaScript Object Notation. It is a lightweight data format that is easy for humans to read and write, and easy for machines to parse and generate. Most web APIs use JSON because it works natively with JavaScript and is supported by virtually all programming languages.

</details>
