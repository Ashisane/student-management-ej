@echo off
echo --- Exp 9: Public /hello ---
curl -i http://localhost:8081/hello
echo.

echo --- Exp 9: Unauthenticated /students (401) ---
curl -i http://localhost:8081/students
echo.

echo --- Exp 9: Wrong credentials (401) ---
curl -i -u admin:wrong123 http://localhost:8081/students
echo.

echo --- Exp 4/9: GET all students ---
curl -i -u admin:admin123 http://localhost:8081/students
echo.

echo --- Exp 5: Derived queries ---
curl -i -u admin:admin123 http://localhost:8081/students/search/name/Rahul
echo.
curl -i -u admin:admin123 http://localhost:8081/students/search/name/contains/Rah
echo.
curl -i -u admin:admin123 http://localhost:8081/students/search/email/rahul@example.com
echo.

echo --- Exp 5: Pagination and Sorting ---
curl -i -u admin:admin123 "http://localhost:8081/students/page?page=0&size=2"
echo.
curl -i -u admin:admin123 http://localhost:8081/students/sort/name
echo.

echo --- Exp 6: Courses and One-to-Many ---
curl -i -u admin:admin123 http://localhost:8081/courses
echo.
curl -i -u admin:admin123 http://localhost:8081/students/1
echo.

echo --- Exp 7: Validation (400) ---
curl -i -u admin:admin123 -X POST http://localhost:8081/students -H "Content-Type: application/json" -d "{\"name\":\"\",\"email\":\"not-an-email\"}"
echo.

echo --- Exp 8: CRUD lifecycle (POST, GET, PUT, DELETE) ---
curl -i -u admin:admin123 -X POST http://localhost:8081/students -H "Content-Type: application/json" -d "{\"name\":\"Karan Verma\",\"email\":\"karan@example.com\"}"
echo.
curl -i -u admin:admin123 http://localhost:8081/students/11
echo.
curl -i -u admin:admin123 -X PUT http://localhost:8081/students/11 -H "Content-Type: application/json" -d "{\"name\":\"Karan Sharma\",\"email\":\"karan.sharma@example.com\"}"
echo.
curl -i -u admin:admin123 -X DELETE http://localhost:8081/students/11
echo.
curl -i -u admin:admin123 http://localhost:8081/students/11
echo.
