from flask import Flask,jsonify,request
from datetime import datetime

app = Flask(__name__)

@app.route("/")
def home():
    return "welcome to API"
@app.route("/about")
def about(): 
 return jsonify({"app": "Python API", "version": "1.0"})

@app.route("/time") 
def current_time(): 
 now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
 return jsonify({"current_time": now})
 
@app.route("/greet/<name>")
def greet(name):
    return jsonify ({"message:"f"Hello, {name}"})

@app.route("/echo", methods =["post"])
def echo():
   data = request.get_json()
   return jsonify(data)

#assignment---q1'

# In-memory data store
students = [
    {"id": 1, "name": "Aarav", "grade": "A", "email": "aarav@school.com"},
    {"id": 2, "name": "Priya", "grade": "B", "email": "priya@school.com"},
    {"id": 3, "name": "Rohan", "grade": "A", "email": "rohan@school.com"}
]
 
next_id = 4
 
#Get all students
@app.route("/students", methods=["GET"])
def get_students():
    return jsonify(students), 200

 
#Get one student by ID
@app.route("/students/<int:id>", methods=["GET"])
def get_student(id):
    for student in students:
        if student["id"] == id:
            return jsonify(student), 200
 
    return jsonify({"error": "Student not found"}), 404
 
#Create a new student (POST)
@app.route("/students", methods=["POST"])
def add_student():
    global next_id
 
    data = request.get_json()
 
    for field in ["name", "grade", "email"]:
        if field not in data:
            return jsonify({"error": f"Missing required field: {field}"}), 400
 
    new_student = {
        "id": next_id,
        "name": data["name"],
        "grade": data["grade"],
        "email": data["email"]
    }
 
    students.append(new_student)
    next_id += 1
 
    return jsonify(new_student), 201
 
#Update an existing student (PUT)
@app.route("/students/<int:id>", methods=["PUT"])
def update_student(id):
    data = request.get_json()
 
    for student in students:
        if student["id"] == id:
            student["name"] = data.get("name", student["name"])
            student["grade"] = data.get("grade", student["grade"])
            student["email"] = data.get("email", student["email"])
 
            return jsonify(student), 200
 
    return jsonify({"error": "Student not found"}), 404
 
#Delete a student (DELETE)
@app.route("/students/<int:id>", methods=["DELETE"])
def delete_student(id):
    for student in students:
        if student["id"] == id:
            students.remove(student)
            return jsonify({"message": "Student deleted"}), 200
 
    return jsonify({"error": "Student not found"}), 404
 
 
# @app.route("/echo", methods = ["POST"])
# def echo():
#     data = request.get_json()
#     return jsonify(data)
 
 
# Run Flask application
if __name__ == "__main__":
    app.run(debug=True,port=5000)
 