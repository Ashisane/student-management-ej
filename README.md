# Student Management (Enterprise Java Practical: Experiments 3 to 9)

Spring Boot REST API for managing students and their courses, built step by step from Experiment 3 to Experiment 9.


## How a Request Moves Through the App

```text
Client (Browser / cURL / MockMvc)
  |
  v
SecurityConfig (Exp 9)
  |-- GET /hello -------------> Allowed without login
  |-- Any other URL ----------> Checks Basic Auth (admin / admin123)
  |                             Invalid / missing -> 401 Unauthorized
  v
HelloController (Exp 3, 5, 6, 7)
  |-- Runs @Valid on POST / PUT (Exp 7)
  |     |-- Invalid fields ---> GlobalExceptionHandler -> 400 Bad Request
  v
StudentRepository / CourseRepository (Exp 4, 5, 6)
  |
  v
MySQL: studentdb (tables: students, course)
```

## How the 7 Experiments Build Up

```text
Exp 3: In-memory CRUD (ArrayList)
  |
  v
Exp 4: Replace ArrayList with MySQL + Spring Data JPA
  |
  v
Exp 5: Add search queries, pagination, and sorting
  |
  v
Exp 6: Add Course entity (One Student -> Many Courses)
  |
  v
Exp 7: Add @Valid input checks + GlobalExceptionHandler
  |
  v
Exp 8: Switch ID to AUTO_INCREMENT + cURL + JUnit MockMvc tests
  |
  v
Exp 9: Add Spring Security Basic Auth (public /hello, protected APIs)
```

---

## Experiments One by One

### Experiment 3: Basic CRUD REST API (In-Memory)

- Goal: Build Create, Read, Update, and Delete endpoints for students using a Java `ArrayList`.
- Files: `Student.java`, `HelloController.java`.
- Initial data used:
  - 1: Rahul (`rahul@example.com`)
  - 2: Priya (`priya@example.com`)
  - 3: Amit (`amit@example.com`)
- Endpoints:
  - `GET /students` - list all students
  - `POST /students` - add a student (tested with Neha, id 4)
  - `GET /students/{id}` - get one student by ID (404 if missing)
  - `PUT /students/{id}` - update name and email (tested by updating Priya to Priya Sharma)
  - `DELETE /students/{id}` - delete a student (tested on id 3, then checked 404)

### Experiment 4: MySQL Database and Spring Data JPA

- Goal: Save student records in MySQL instead of keeping them only in memory.
- Setup:
  - Created database `studentdb` in MySQL.
  - Added `spring-boot-starter-data-jpa` and `mysql-connector-j` in `pom.xml`.
  - Added database URL, username, password, and Hibernate settings in `application.properties`.
- Code changes:
  - Marked `Student.java` with `@Entity`, `@Table(name = "students")`, and `@Id`.
  - Created `StudentRepository` extending `JpaRepository<Student, Integer>`.
  - Updated `HelloController` to call `findAll()`, `save()`, `findById()`, `existsById()`, and `deleteById()`.
- Data inserted: Rahul (id 1). Restarted app and ran `SELECT * FROM students;` to confirm data stayed in MySQL.

### Experiment 5: Derived Queries, Pagination, and Sorting

- Goal: Search, page, and sort database rows without writing manual SQL.
- Code changes:
  - Added three methods in `StudentRepository`:
    - `findByName(String name)`
    - `findByNameContaining(String keyword)`
    - `findByEmail(String email)`
  - Added endpoints in `HelloController`:
    - `GET /students/search/name/{name}`
    - `GET /students/search/name/contains/{keyword}`
    - `GET /students/search/email/{email}`
    - `GET /students/page?page=0&size=2`
    - `GET /students/sort/name`
- Data added: Priya (2), Amit (3), Neha (4), Ravi (5), giving 5 students in total.

### Experiment 6: One-to-Many Relationship (Student and Course)

- Goal: Link one student to multiple courses using JPA relationships.
- Code changes:
  - Created `Course.java` with `@Id`, `@GeneratedValue(strategy = GenerationType.IDENTITY)`, `courseName`, `credits`, and `@ManyToOne` `student`.
  - Created `CourseRepository`.
  - Added `@OneToMany(mappedBy = "student", cascade = CascadeType.ALL, orphanRemoval = true)` `List<Course> courses` in `Student.java`.
  - Added `@JsonManagedReference` on `Student.courses` and `@JsonBackReference` on `Course.student` to stop infinite JSON loops.
  - Added endpoints:
    - `GET /courses`
    - `POST /students/{studentId}/courses`
- Data added for Rahul (id 1):
  - Enterprise Java (4 credits)
  - Database Management Systems (3 credits)

### Experiment 7: Input Validation and Global Exception Handling

- Goal: Block bad input and send back clean JSON error messages with HTTP 400.
- Code changes:
  - Added `spring-boot-starter-validation` to `pom.xml`.
  - Added `@NotBlank` on `name` and `email`, plus `@Email` on `email` in `Student.java`.
  - Added `@Valid` to `POST /students` and `PUT /students/{id}` in `HelloController.java`.
  - Created `exception/GlobalExceptionHandler.java` with `@RestControllerAdvice` and `@ExceptionHandler(MethodArgumentNotValidException.class)`.
- Tested:
  - Invalid POST (blank name, bad email) -> HTTP 400 with field error JSON.
  - Valid POST -> saved Neha Sharma (id 10, `neha@example.com`).
  - Invalid PUT on id 10 -> HTTP 400, existing record stayed unchanged.

### Experiment 8: cURL Testing and Automated Tests (JUnit + MockMvc)

- Goal: Auto-generate student IDs in MySQL and test the API with both `curl` and JUnit.
- Changes:
  - Updated `students.id` column to `AUTO_INCREMENT` and switched `Student.id` to `@GeneratedValue(strategy = GenerationType.IDENTITY)` with `Integer id`.
  - Added `StudentManagementApplicationTests.java` using `@SpringBootTest` and `@AutoConfigureMockMvc` to test context loading, `GET /hello`, and validation errors on `POST /students`.
- Tested full CRUD flow with `curl`:
  - `POST /students` (Karan Verma -> gets auto-generated ID 11)
  - `GET /students/11`
  - `PUT /students/11` (updated to Karan Sharma)
  - `DELETE /students/11` -> `Student deleted successfully`
  - `GET /students/11` -> HTTP 404

### Experiment 9: Spring Security (HTTP Basic Auth)

- Goal: Protect the API so only logged-in users can read or change records.
- Code changes:
  - Added `spring-boot-starter-security` to `pom.xml`.
  - Set `spring.security.user.name=admin` and `spring.security.user.password=admin123` in `application.properties`.
  - Created `config/SecurityConfig.java`:
    - Disables CSRF for local HTTP Basic API calls.
    - Leaves `GET /hello` open to everyone.
    - Requires HTTP Basic login for all other endpoints.
- Tested:
  - `GET /hello` without login -> 200 OK
  - `GET /students` without login -> 401 Unauthorized
  - `GET /students` with `admin:wrong123` -> 401 Unauthorized
  - `GET /students` with `admin:admin123` -> 200 OK

---

## Project Layout

```text
student-management/
  pom.xml
  seed.sql
  start-mysql.cmd
  test-api.cmd
  README.md
  src/main/resources/
    application.properties
  src/main/java/com/example/ucs067/studentmanagement/
    StudentManagementApplication.java
    Student.java
    Course.java
    config/SecurityConfig.java
    controller/HelloController.java
    exception/GlobalExceptionHandler.java
    repository/StudentRepository.java
    repository/CourseRepository.java
  src/test/java/com/example/ucs067/studentmanagement/
    StudentManagementApplicationTests.java
```

## Quick Commands

1. Start MySQL (only needed if MySQL is not already running after a reboot):
```cmd
start-mysql.cmd
```

2. Load the exact lab dataset into `studentdb`:
```cmd
mysql -u root -pMySQL@12345 < seed.sql
```

3. Run automated JUnit tests:
```cmd
mvn test
```

4. Start the Spring Boot app:
```cmd
mvn spring-boot:run
```

5. Run all `curl` checks in another Command Prompt window:
```cmd
test-api.cmd
```
