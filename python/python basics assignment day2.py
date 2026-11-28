'''a = 23
b = 100.5
c = "jyotsna"
d = True 
        
print(f"addition: {a + b}")
print(f"multiplication: {a * b}")
print(f"subtraction: {a - b}")
print(f"division: {a / b}")
print(f"floor division: {a // b}")
print(f"reminder: {a % b}")
print(f"exponent: {a ** b}")
print(f"Name: {c}")
print(f"Boolean value: {d}")'''

'''def calculate(a,b):
    addition = a+b
    multiplication = a*b
    division = a/b
    substraction = a-b

    return addition , substraction ,multiplication,division

print(calculate(10,15))
print(calculate(20,20))
print(calculate(30,40))'''

'''for i in range(1,11):
  for j in range(1,11):
    print(i * j, end ="\t")
  print()'''

temperature = float(input("Enter temperature:"))
unit = input("Enter unit(C/F):").upper()
if unit == "C":
  fahrenheit = (temperature *9/5) + 3532
  print(f"temperature in fahrenheit:{fahrenheit}F")
elif unit == "F":
  celsius = (temperature - 32) * 5/9
  print(f"temperature in celsius:{celsius}C")
else:
    print("Invalid unit. Please enter C or F.")
  






    






