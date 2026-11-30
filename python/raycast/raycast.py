import math
import os
import time

MAP = [
	"########",
	"#......#",
	"#..##..#",
	"#......#",
	"#.##...#",
	"#......#",
	"########"
]
WIDTH, HEIGHT = 60, 20
DEG_1  = math.pi / 180
DEG_LO = 20 * DEG_1
DEG_MD = 90 * DEG_1
DEG_HI = 120 * DEG_1
FOV = DEG_MD
MAX_DEPTH = 12

player_x, player_y = 2.5, 2.5
angle = 0.0

def cast_ray(ray_angle):
	distance = 0.0;
	dx = math.cos(ray_angle)
	dy = math.sin(ray_angle)
	while distance < MAX_DEPTH:
		distance += 0.05
		x = int(player_x + dx * distance)
		y = int(player_y + dy * distance)
		if MAP[y][x] == "#":
			return distance
	return MAX_DEPTH		

def render():
	screen = []
	for y in range(HEIGHT):
		screen.append([" "] * WIDTH)
	for x in range(WIDTH):
		ray_angle = angle - FOV / 2 + (x / WIDTH) * FOV
		distance = cast_ray(ray_angle)
		distance *= math.cos(ray_angle - angle)
		wall_height = int(HEIGHT / max(distance, 0.1))
		top = max(0, (HEIGHT - wall_height) // 2)
		bottom = min(HEIGHT, (HEIGHT + wall_height) // 2)
		for y in range(top, bottom):
			screen[y][x]="#"
		for y in range(bottom, HEIGHT):
			screen[y][x]="."
	return "\n".join("".join(row) for row in screen)

def cls():	
	return os.system( "clear" )

def prompt( s ):
	print("\nQ = Quit")
	print("A = Turn Left, D = Turn Right")
	print("N = FOV Narrow, W = FOV Widen")
	deg = int(FOV / DEG_1)
	print("FOV = ", deg)
	cmd = input(s).lower()
	return cmd

try:
	while True:
		cls()
		print(render())
		cmd = prompt("\nMove: ")
		if cmd == "q":
			break
		elif cmd == "a":
			angle -= 0.2
		elif cmd == "d":
			angle += 0.2
		elif cmd == "n":
			FOV -= DEG_1
			if  FOV < DEG_LO:
				FOV = DEG_LO
		elif cmd == "w":
			FOV += DEG_1
			if  FOV > DEG_HI:
				FOV = DEG_HI
except KeyboardInterrupt:
	pass
print("Finished")


