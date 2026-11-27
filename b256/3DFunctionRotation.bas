# *************************************************
# 3D Rotations of 2D functions
# *************************************************
# sliders for Function , Height , ViewAngle
# animatable : Function, Height, ViewAngle
# ******************************
# Some variables
# ******************************
# Initial variables for function shown as default
Anim = 0
ViewAnim = 0
HeightAnim = 0
FunctionAnim = 0
ViewAngle = 20
ViewAngleInc = 1
Height = 100: Height_min = 40 : Height_max = 300
HeightInc = 2
Func = 2: Funct_min = 2 : Funct_max = 6
FuncInc = 0.1
Persp = 0.5 : ycorr = 322
#'y0=0
bb=1
#tt=1
# Checkbox arrays
global check_label$,check_state
dim check_label$(3)
dim check_state(3)
check_label$={"View Animation","Height Animation","Function Animation"}
check_state={0,0,0}
# Variables used in 'call' subroutines
global Height, FunctionX, FunctionY, FunctionZ, Radian, sp_heigth,sp_array_list$
global sp_up_topleft_x, sp_up_topleft_y, sp_up_botright_x, sp_up_botright_y
# ******************************
# Boiler plate for a nice canvas
# ******************************
graphsize 1002, 800
CLG
editvisible 1		#put to zero if all ok
outputvisible 1	    #put to zero if all ok
fastgraphics
clickclear
#********************************
# Startup screen with intro text
#********************************
color grey
rect 0,0,1000,800
# Slider element
# draw the slider control and capture it as a sprite
color black
circle 160,160,7
color darkgrey
circle 160,160,6
color rgb(200,200,200)
circle 160,160,5
color white
circle 162,158,2
spritedim 3
spriteslice 0,153,153,15,15
spriteslice 1,153,153,15,15
spriteslice 2,153,153,15,15
color grey
rect 140,140,40,40
color blue
rect 0,0,1000,800
color grey
rect  2,28,996,770
color white
font "Tahoma",14,100
text 370,2,"3D Rotations of 2D functions"
font "Arial",14,100
text 978,3, "X"
color black
font "Tahoma",18,100
text 390,50,"Fun with Functions"
font "Tahoma",12,100
text 100,125,"From Wikipedia: "
text 140,175,"To create a 3D surface plot of a 2D function f(x,y), you generate a grid of x and y values, "
text 140,200, "compute z = f(x,y) for every point on that grid, and plot the resulting coordinate matrix "
text 140,225,"matrix using a 3D plotting algorithm  "
text 100,275,"The f(x,y) functions we will use here are:  "
font "Tahoma",16,100
text 190,325,"Function1:   f(x,y) = exp (-( x² + y² )    "
font "Tahoma",12,100
text 540,330,"    This is e to the power of -( x² + y² )"
text 140,375, ""
text 100,400, " For the other functions, we let r be the hypothenuse of x and y.   (so r = sqr(x*x + y*y))"
font "Tahoma",16,100
text 190,450,"Function2:   f(x,y) = cos(r) - cos(3*r)/3 + cos(5*r)/5 - cos(7*r)/7"
text 190,495,"Function3:   f(x,y) = sin(r)/r"
text 190,540,"Function4:   f(x,y) = exp * cos(r/16)    "
font "Tahoma",12,100
text 100,650,"Other functions are also possible and can be added (with some effort)"
#give the text a nice outline border
g_locx=50
g_locy=100
g_width=900
g_height=600
g_label$=""
call grouper(g_locx, g_locy, g_width, g_height, g_label$)
#set up the "start" button to leave the info screen
b_start_locx=440
b_start_locy=750
b_start_width=80
b_start_height=40
b_start_text$="start!"
b_start_textsize=16
b_start_offsetx=15
b_start_offsety=6
b_start_ini=0
call button(b_start_locx, b_start_locy, b_start_width, b_start_height, b_start_text$, b_start_textsize, b_start_offsetx, b_start_offsety, b_start_ini)
#Now, we wait until someone presses that Start button or presses the 'close' button upper right
while bb=1
	if mousex>b_start_locx and mousex < b_start_locx+b_start_width then
		if mousey >b_start_locy and mousey < b_start_locy+b_start_height then
			if clickb=1 then
				call button(b_start_locx, b_start_locy, b_start_width, b_start_height, b_start_text$, b_start_textsize, b_start_offsetx, b_start_offsety, 1)
				bb=2
				clickclear
			endif
		endif
	endif
	#close and clear the program
	if mousex >970 and mousex<1001 then
		if mousey < 27 then
			if clickb then
				clg
				spritehide 0
				spritehide 1
				refresh
				end
			endif
		endif
	endif
end while
#******************************
# Main Function Display screen
#******************************
color blue
rect 0,0,1000,800
color grey
rect  2,28,996,770
color white
font "Tahoma",14,100
text 370,2,"3D Rotations of 2D functions"
font "Arial",14,100
text 978,3, "X"
font "Arial",10,100
color black
#settings for the entry field where ViewAngle values appear and drawing it
text 35,65,"ViewAngle"
d_View_cell_r=1
d_View_cell_d=1
d_View_startx=130
d_View_starty=65
d_View_width=40
d_View_height=15
d_View_offsetx=20
d_View_offsety=12
d_View_color=1 # white
call drawing(d_View_cell_r,d_View_cell_d,d_View_startx,d_View_starty,d_View_width,d_View_height,d_View_offsetx,d_View_offsety,d_View_color)
#settings for the slider for ViewAngle and drawing it
sl_View_locx_start=200
sl_View_locy_start=70
sl_View_locx_end=480
sl_View_locy_end=70
sl_View_orient=1
call drawslider(sl_View_locx_start, sl_View_locy_start, sl_View_locx_end, sl_View_locy_end, sl_View_orient,0)
color black
#settings for the entry field where HeightScale values appear and drawing it
text 500,65,"Height"
d_Height_cell_r=1
d_Height_cell_d=1
d_Height_startx=550
d_Height_starty=65
d_Height_width=40
d_Height_height=15
d_Height_offsetx=20
d_Height_offsety=12
d_Height_color=1 # white
call drawing(d_Height_cell_r,d_Height_cell_d,d_Height_startx,d_Height_starty,d_Height_width,d_Height_height,d_Height_offsetx,d_Height_offsety,d_Height_color)
#settings for the slider for HeightScale and drawing it
sl_Height_locx_start=620
sl_Height_locy_start=70
sl_Height_locx_end=930
sl_Height_locy_end=70
sl_Height_orient=1
call drawslider(sl_Height_locx_start, sl_Height_locy_start, sl_Height_locx_end, sl_Height_locy_end, sl_Height_orient,1)
spriteplace 1,720,sl_Height_locy_start+5
color black
#settings for the entry field where FunctionScale values appear and drawing it
text 35,120,"FunctionScale"
d_Function_cell_r=1
d_Function_cell_d=1
d_Function_startx=130
d_Function_starty=115
d_Function_width=40
d_Function_height=15
d_Function_offsetx=20
d_Function_offsety=12
d_Function_color=1 # white
call drawing(d_Function_cell_r,d_Function_cell_d,d_Function_startx,d_Function_starty,d_Function_width,d_Function_height,d_Function_offsetx,d_Function_offsety,d_Function_color)
#settings for the slider for slider for FunctionScale and drawing it
sl_Function_locx_start=200
sl_Function_locy_start=120
sl_Function_locx_end=980
sl_Function_locy_end=120
sl_Function_orient=1
call drawslider(sl_Function_locx_start, sl_Function_locy_start, sl_Function_locx_end, sl_Function_locy_end, sl_Function_orient,2)
#settings for the main 640x480 drawing area
d_main_cell_r=1
d_main_cell_d=1
d_main_startx=170
d_main_starty=150
d_main_width=810
d_main_height=630
d_main_offsetx=0
d_main_offsety=0
d_main_color=0 # 0=black, 1=white
call  drawing(d_main_cell_r,d_main_cell_d,d_main_startx,d_main_starty,d_main_width,d_main_height,d_main_offsetx,d_main_offsety,d_main_color)
color black
#print initial ViewAngle, Height and Function values in their respective cells
font "Tahoma",12,100
text d_View_startx+5,d_View_starty-2,ViewAngle
text d_Height_startx+5,d_Height_starty-2,Height
text d_Function_startx+5,d_Function_starty-2,Func
#set up the "Start" button to set off Animation
b_start_locx=60
b_start_locy=600
b_start_width=85
b_start_height=40
b_start_text$="Start"
b_start_textsize=12
b_start_offsetx=22
b_start_offsety=10
b_start_ini2=0
call button(b_start_locx, b_start_locy, b_start_width, b_start_height, b_start_text$, b_start_textsize, b_start_offsetx, b_start_offsety, b_start_ini2)
#set up the "Reset" button to stop the Animation
b_reset_locx=60
b_reset_locy=680
b_reset_width=85
b_reset_height=40
b_reset_text$="Reset!"
b_reset_textsize=12
b_reset_offsetx=18
b_reset_offsety=10
b_reset_ini=0
call button(b_reset_locx, b_reset_locy, b_reset_width, b_reset_height, b_reset_text$, b_reset_textsize, b_reset_offsetx, b_reset_offsety, b_reset_ini)
# set up the 'View Animation', 'Height Animation' and 'Function Animation' checkboxes
elements=3
ch_locx=30
ch_locy_top=450
ch_locy_bot=510
call checkbox(elements, ch_locx,  ch_locy_top, ch_locy_bot)

# Set up the Function selector
sp_Funct_color = 1
sp_Funct_locx=40:sp_Funct_locy=350
sp_Funct_width=80:sp_Funct_heigth=20
sp_offsetx=0:sp_offsety= 0
sp_insetx=0.05:sp_insety=0.1
sp_Funct_array=1
sp_Funct_array_shown=0
sp_Funct_array_max=3
sp_Funct_filler1=0
sp_Funct_filler2=0
color black
font "Tahoma",13,100
text sp_Funct_locx-30,sp_Funct_locy-30,"Function Selector"
dim sp_Funct_list$(12)
sp_Funct_list$={"Function1","Function2","Function3","Function4"}
dim sp_array_list$(12)
for i = 0 to sp_Funct_array_max
	sp_array_list$[i]=sp_Funct_list$[i]
next i
call spinner(sp_Funct_color, sp_Funct_locx, sp_Funct_locy, sp_Funct_width, sp_Funct_heigth, sp_offsetx, sp_offsety, sp_insetx, sp_insety, sp_Funct_array, sp_Funct_array_shown, sp_Funct_array_max, sp_Funct_filler1, sp_Funct_filler2)
sp_Funct_up_x=sp_up_topleft_x
sp_Funct_up_y=sp_up_topleft_y
sp_Funct_down_x=sp_up_botright_x
sp_Funct_down_y=sp_up_botright_y
sp_Funct_updown_width=sp_heigth
sp_Funct_updown_heigth=sp_heigth/2
refresh
#***************************************************
# Main Loop
#**************************************************
while 1=1
	#close and clear the program
	if mousex >982 and mousex<1001 then
		if mousey < 27 then
			if clickb then
				clg
				spritehide 0
				spritehide 1
				spritehide 2
				refresh
				end
			endif
		endif
	endif
	clickclear
	#here, we set up the initial state of the system (ViewAngle, HeightScale, FunctionScale and both animation checkboxes)	#***************************************************************************************************************************
	#Choose another function
	if mousex>sp_Funct_up_x and mousex < sp_Funct_up_x+sp_Funct_updown_width then
		if mousey >sp_Funct_up_y and mousey < sp_Funct_up_y+sp_Funct_updown_heigth then
			if clickb=1 or mouseb=1 then
				#clicked up-button on Funct
				sp_Funct_array_shown=sp_Funct_array_shown + 1
				if sp_Funct_array_shown>sp_Funct_array_max then sp_Funct_array_shown = 0
				call spinner(sp_Funct_color, sp_Funct_locx, sp_Funct_locy, sp_Funct_width, sp_Funct_heigth, sp_offsetx, sp_offsety, sp_insetx, sp_insety, sp_Funct_array, sp_Funct_array_shown, sp_Funct_array_max, sp_Funct_filler1, sp_Funct_filler2)
				refresh
				#based on the function , set its variables and show its values
				begin case
					case sp_Funct_array_shown = 0	# Function1
						Height = 100: Height_min = 40 : Height_max = 200
						Func = 2: Funct_min = 2 : Funct_max = 6 : FuncInc = 0.1
						Persp = 0.5 : ycorr = 322
						call drawing(d_View_cell_r,d_View_cell_d,d_View_startx,d_View_starty,d_View_width,d_View_height,d_View_offsetx,d_View_offsety,d_View_color)
						call drawing(d_Height_cell_r,d_Height_cell_d,d_Height_startx,d_Height_starty,d_Height_width,d_Height_height,d_Height_offsetx,d_Height_offsety,d_Height_color)
						call drawing(d_Function_cell_r,d_Function_cell_d,d_Function_startx,d_Function_starty,d_Function_width,d_Function_height,d_Function_offsetx,d_Function_offsety,d_Function_color)
						font "Tahoma",12,100
						color black
						text d_View_startx+5,d_View_starty-2,20
						text d_Height_startx+5,d_Height_starty-2,Height_min
						text d_Function_startx+5,d_Function_starty-2,Funct_min
					case sp_Funct_array_shown = 1	# Function2
						Height_min = 1 : Height_max = 250
						Func = 150: Funct_min = 100 : Funct_max = 200 : FuncInc = 3
						Persp = 0.25 : ycorr = 222
						call drawing(d_View_cell_r,d_View_cell_d,d_View_startx,d_View_starty,d_View_width,d_View_height,d_View_offsetx,d_View_offsety,d_View_color)
						call drawing(d_Height_cell_r,d_Height_cell_d,d_Height_startx,d_Height_starty,d_Height_width,d_Height_height,d_Height_offsetx,d_Height_offsety,d_Height_color)
						call drawing(d_Function_cell_r,d_Function_cell_d,d_Function_startx,d_Function_starty,d_Function_width,d_Function_height,d_Function_offsetx,d_Function_offsety,d_Function_color)
						font "Tahoma",12,100
						color black
						text d_View_startx+5,d_View_starty-2,20
						text d_Height_startx+5,d_Height_starty-2,Height_min
						text d_Function_startx+5,d_Function_starty-2,Funct_min
					case sp_Funct_array_shown = 2	# Function3
						Height_min = 1 : Height_max = 250
						Func = 1000: Funct_min = 700 : Funct_max = 1300 : FuncInc = 9
						call drawing(d_View_cell_r,d_View_cell_d,d_View_startx,d_View_starty,d_View_width,d_View_height,d_View_offsetx,d_View_offsety,d_View_color)
						call drawing(d_Height_cell_r,d_Height_cell_d,d_Height_startx,d_Height_starty,d_Height_width,d_Height_height,d_Height_offsetx,d_Height_offsety,d_Height_color)
						call drawing(d_Function_cell_r,d_Function_cell_d,d_Function_startx,d_Function_starty,d_Function_width,d_Function_height,d_Function_offsetx,d_Function_offsety,d_Function_color)
						font "Tahoma",12,100
						color black
						text d_View_startx+5,d_View_starty-2,20
						text d_Height_startx+5,d_Height_starty-2,Height_min
						text d_Function_startx+5,d_Function_starty-2,Funct_min
					case sp_Funct_array_shown = 3	# Function4
						Height_min = 1 : Height_max = 250
						Func = 7000: Funct_min = 7000 : Funct_max = 9999 : FuncInc = 25
						Persp = 0.3 : ycorr = 250
						call drawing(d_View_cell_r,d_View_cell_d,d_View_startx,d_View_starty,d_View_width,d_View_height,d_View_offsetx,d_View_offsety,d_View_color)
						call drawing(d_Height_cell_r,d_Height_cell_d,d_Height_startx,d_Height_starty,d_Height_width,d_Height_height,d_Height_offsetx,d_Height_offsety,d_Height_color)
						call drawing(d_Function_cell_r,d_Function_cell_d,d_Function_startx,d_Function_starty,d_Function_width,d_Function_height,d_Function_offsetx,d_Function_offsety,d_Function_color)
						font "Tahoma",12,100
						color black
						text d_View_startx+5,d_View_starty-2,20
						text d_Height_startx+5,d_Height_starty-2,Height_min
						text d_Function_startx+5,d_Function_starty-2,Funct_min
				end case
				clickclear
				pause 0.5
			endif
		else
			if mousey >sp_Funct_down_y and mousey < sp_Funct_down_y+sp_Funct_updown_heigth then
				if clickb=1 or mouseb = 1 then
					#clicked down-button on Funct
					sp_Funct_array_shown=sp_Funct_array_shown - 1
					if sp_Funct_array_shown<0 then sp_Funct_array_shown = sp_Funct_array_max
					call spinner(sp_Funct_color, sp_Funct_locx, sp_Funct_locy, sp_Funct_width, sp_Funct_heigth, sp_offsetx, sp_offsety, sp_insetx, sp_insety, sp_Funct_array, sp_Funct_array_shown, sp_Funct_array_max, sp_Funct_filler1, sp_Funct_filler2)
					refresh
					#based on the function , set its variables and show its values
					begin case
						case sp_Funct_array_shown = 0	# Function1
							Height = 100: Height_min = 40 : Height_max = 200
							Func = 2: Funct_min = 2 : Funct_max = 6: FuncInc = 0.1
							Persp = 0.5 : ycorr = 322
							call drawing(d_View_cell_r,d_View_cell_d,d_View_startx,d_View_starty,d_View_width,d_View_height,d_View_offsetx,d_View_offsety,d_View_color)
							call drawing(d_Height_cell_r,d_Height_cell_d,d_Height_startx,d_Height_starty,d_Height_width,d_Height_height,d_Height_offsetx,d_Height_offsety,d_Height_color)
							call drawing(d_Function_cell_r,d_Function_cell_d,d_Function_startx,d_Function_starty,d_Function_width,d_Function_height,d_Function_offsetx,d_Function_offsety,d_Function_color)
							font "Tahoma",12,100
							color black
							text d_View_startx+5,d_View_starty-2,20
							text d_Height_startx+5,d_Height_starty-2,Height_min
							text d_Function_startx+5,d_Function_starty-2,Funct_min
						case sp_Funct_array_shown = 1	# Function2
							Height_min = 1 : Height_max = 250
							Func = 150: Funct_min = 100 : Funct_max = 200: FuncInc = 3
							Persp = 0.25 : ycorr = 222
							call drawing(d_View_cell_r,d_View_cell_d,d_View_startx,d_View_starty,d_View_width,d_View_height,d_View_offsetx,d_View_offsety,d_View_color)
							call drawing(d_Height_cell_r,d_Height_cell_d,d_Height_startx,d_Height_starty,d_Height_width,d_Height_height,d_Height_offsetx,d_Height_offsety,d_Height_color)
							call drawing(d_Function_cell_r,d_Function_cell_d,d_Function_startx,d_Function_starty,d_Function_width,d_Function_height,d_Function_offsetx,d_Function_offsety,d_Function_color)
							font "Tahoma",12,100
							color black
							text d_View_startx+5,d_View_starty-2,20
							text d_Height_startx+5,d_Height_starty-2,Height_min
							text d_Function_startx+5,d_Function_starty-2,Funct_min
						case sp_Funct_array_shown = 2	# Function3
							Height_min = 1 : Height_max = 250
							Func = 1000: Funct_min = 700 : Funct_max = 1300: FuncInc = 9
							call drawing(d_View_cell_r,d_View_cell_d,d_View_startx,d_View_starty,d_View_width,d_View_height,d_View_offsetx,d_View_offsety,d_View_color)
							call drawing(d_Height_cell_r,d_Height_cell_d,d_Height_startx,d_Height_starty,d_Height_width,d_Height_height,d_Height_offsetx,d_Height_offsety,d_Height_color)
							call drawing(d_Function_cell_r,d_Function_cell_d,d_Function_startx,d_Function_starty,d_Function_width,d_Function_height,d_Function_offsetx,d_Function_offsety,d_Function_color)
							font "Tahoma",12,100
							color black
							text d_View_startx+5,d_View_starty-2,20
							text d_Height_startx+5,d_Height_starty-2,Height_min
							text d_Function_startx+5,d_Function_starty-2,Funct_min
						case sp_Funct_array_shown = 3	# Function4
							Height_min = 1 : Height_max = 250
							Func = 7000: Funct_min = 7000 : Funct_max = 9999 : FuncInc = 25
							Persp = 0.3 : ycorr = 250
							call drawing(d_View_cell_r,d_View_cell_d,d_View_startx,d_View_starty,d_View_width,d_View_height,d_View_offsetx,d_View_offsety,d_View_color)
							call drawing(d_Height_cell_r,d_Height_cell_d,d_Height_startx,d_Height_starty,d_Height_width,d_Height_height,d_Height_offsetx,d_Height_offsety,d_Height_color)
							call drawing(d_Function_cell_r,d_Function_cell_d,d_Function_startx,d_Function_starty,d_Function_width,d_Function_height,d_Function_offsetx,d_Function_offsety,d_Function_color)
							font "Tahoma",12,100
							color black
							text d_View_startx+5,d_View_starty-2,20
							text d_Height_startx+5,d_Height_starty-2,Height_min
							text d_Function_startx+5,d_Function_starty-2,Funct_min
					end case
					clickclear
					pause 0.5
				endif
			endif
		endif
	endif
	font "Tahoma",12,100
	color black
	#calculate the ViewAngle slider button if position of the mouse is over slider
	if mousey > sl_View_locy_start-8 and mousey < sl_View_locy_end+8 and mousex < 480 +5 then
		while mouseb=1
			if mousex < sl_View_locx_start then
				ViewAngle=20
			else
				if mousex > sl_View_locx_end then
					ViewAngle=160
				else
					call drawing(d_View_cell_r,d_View_cell_d,d_View_startx,d_View_starty,d_View_width,d_View_height,d_View_offsetx,d_View_offsety,d_View_color)
					color black
					ViewAngle=(mousex-sl_View_locx_start)/2.8+20
					font "Tahoma",12,100
					text d_View_startx+5,d_View_starty-2,int(ViewAngle)
					spriteplace 0,mousex,sl_View_locy_start+5
					refresh
				end if
			end if
		end while
	else
		#calculate the HeightScale slider button if position of the mouse is over slider
		if mousey > sl_Height_locy_start-8 and mousey < sl_Height_locy_end+8 and mousex > sl_View_locx_end+130 then
			while mouseb=1
				if mousex < sl_Height_locx_start and mousex > sl_View_locx_end+100 then
					Height=Height_min
				else
					if mousex > sl_Height_locx_end then
						Height=Height_max
					else
						call drawing(d_Height_cell_r,d_Height_cell_d,d_Height_startx,d_Height_starty,d_Height_width,d_Height_height,d_Height_offsetx,d_Height_offsety,d_Height_color)
						color black
						Height=((mousex-sl_Height_locx_start)/(sl_Height_locx_end-sl_Height_locx_start))*(Height_max-Height_min)+Height_min
						if Height < Height_min then Height=Height_min
						if Height > Height_max then Height=Height_max
						font "Tahoma",12,100
						text d_Height_startx+5,d_Height_starty-2,int(Height)
						if mousex < sl_Height_locx_start then
							sp_place = sl_Height_locx_start
						else
							sp_place = mousex
						endif
						spriteplace 1,sp_place,sl_Height_locy_start+5
						refresh
					end if
				end if
			end while
		else
			#calculate the FunctionScale slider button if position of the mouse is over slider
			if mousey > sl_Function_locy_start-8 and mousey < sl_Function_locy_end+8 then
				while mouseb=1
					if mousex < sl_Function_locx_start then
						Func=Funct_min
					else
						if mousex > sl_Function_locx_end then
							Func=Funct_max
						else
							call drawing(d_Height_cell_r,d_Function_cell_d,d_Function_startx,d_Function_starty,d_Function_width,d_Function_height,d_Function_offsetx,d_Function_offsety,d_Function_color)
							color black
							Func=((mousex-sl_Function_locx_start)/(sl_Function_locx_end-sl_Function_locx_start))*(Funct_max-Funct_min)+Funct_min
							if Func < Funct_min then Func=Funct_min
							if Func > Funct_max then Func=Funct_max
							font "Tahoma",12,100
							if sp_Funct_array_shown = 0 then
								text d_Function_startx+5,d_Function_starty-2,round(Func,2)
							else
								text d_Function_startx+5,d_Function_starty-2,ceil(Func)
							endif
							spriteplace 2,mousex,sl_Function_locy_start+5
							refresh
						end if
					end if
				end while
			else
				#check for changes on the 'View Animation'-checkbox
				if mousex>ch_locx and mousex < ch_locx + 15 then
					if mousey >ch_locy_top and mousey < ch_locy_top + 15 then
						if clickb=1 or mouseb = 1 then
							if check_state[0]= 0 then
								check_state[0]=1
								color grey
								rect sl_View_locx_start - 10, sl_View_locy_start - 10, sl_View_locx_end-sl_View_locx_start + 20, sl_View_locy_end - sl_View_locy_start + 20
								spritehide 0
								refresh
							else
								check_state[0]=0
								call drawslider(sl_View_locx_start, sl_View_locy_start, sl_View_locx_end, sl_View_locy_end, sl_View_orient,0)
								spriteshow 0
							endif
							clickclear
							call checkbox(elements, ch_locx,  ch_locy_top, ch_locy_bot)
							pause 0.5
						endif
					else

						#check for changes on the 'Height Animation'-checkbox
						if mousey >ch_locy_top +20 and mousey < ch_locy_top + 50 then
							if clickb=1 or mouseb = 1 then
								if check_state[1]= 0 then
									check_state[1]=1
									color grey
									rect sl_Height_locx_start - 10, sl_Height_locy_start - 10, sl_Height_locx_end-sl_Height_locx_start + 20, sl_Height_locy_end - sl_Height_locy_start + 20
									spritehide 1
									refresh
								else
									check_state[1]=0
									call drawslider(sl_Height_locx_start, sl_Height_locy_start, sl_Height_locx_end, sl_Height_locy_end, sl_Height_orient,1)
									spriteshow 1
								endif
								clickclear
								call checkbox(elements, ch_locx,  ch_locy_top, ch_locy_bot)
								pause 0.5
							endif
						else
							#check for changes on the 'Function Animation'-checkbox
							if mousey >ch_locy_top +45 and mousey < ch_locy_top +80 then
								#							color red
								#							rect ch_locx, ch_locy_top+55, 130, 20
								if clickb=1 or mouseb=1 then
									if check_state[2]= 0 then
										check_state[2]=1
										color grey
										rect sl_Function_locx_start - 10, sl_Function_locy_start - 10, sl_Function_locx_end-sl_Function_locx_start + 20, sl_Function_locy_end - sl_Function_locy_start + 20
										spritehide 2
									else
										check_state[2]=0
										call drawslider(sl_Function_locx_start, sl_Function_locy_start, sl_Function_locx_end, sl_Function_locy_end, sl_Function_orient,2)
										spriteshow 2
									endif
									clickclear
									call checkbox(elements, ch_locx,  ch_locy_top, ch_locy_bot)
									pause 0.5
								endif
							endif
						endif
					endif
				endif
			endif
		endif
	endif
	# Check fthe Start button. If clicked, remain in this part of the program (new while)	#************************************************************************************************************
	if mousex>b_start_locx and mousex < b_start_locx+b_start_width and Anim =0 then
		if mousey >b_start_locy and mousey < b_start_locy +b_start_height then
			if clickb=1 or mouseb = 1 then
				clickclear
				b_start_ini2=1
				call button(b_start_locx, b_start_locy, b_start_width, b_start_height, b_start_text$, b_start_textsize, b_start_offsetx, b_start_offsety, b_start_ini2)
				if check_state[0] then
					width=640
					PerspectiveScale = Persp
					FunctionScale = Func
					HeightScale = Height
					ScreenCenterX = width/2
					ScreenCenterY = 480 / 2 +ycorr
					RoundOff = 0.5
					Radian = 4 * atan(1) / 180
					ViewAngle = 20
					ViewAngleInc = 2
					if b_start_ini2 = 1 then
						Anim = 1
						ViewAnim = 1
					end if
				endif
				if check_state[1] then
					width=640
					PerspectiveScale = Persp
					FunctionScale = Func
					HeightScale = Height
					ScreenCenterX = width/2
					ScreenCenterY = 480 / 2 +ycorr
					RoundOff = 0.5
					Radian = 4 * atan(1) / 180
					if b_start_ini2 = 1 then
						Anim = 1
						HeightAnim = 1
					end if
				endif
				if check_state[2] then
					width=640
					PerspectiveScale = Persp
					FunctionScale = Func
					HeightScale = Height
					ScreenCenterX = width/2
					ScreenCenterY = 480 / 2 +ycorr
					RoundOff = 0.5
					Radian = 4 * atan(1) / 180
					if b_start_ini2 = 1 then
						Anim = 1
						FunctionAnim = 1
					end if
				endif
			endif
		endif
	else
		If Anim =1 then
			#		print "viewAnim=";viewAnim;"  HeightAnim=";HeightAnim;"  FunctionAnim=";FunctionAnim
			if ViewAnim = 1 then
				#				print "viewAnim checked"
				ViewAngle = ViewAngle + ViewAngleInc
				if ViewAngle >160 or ViewAngle < 20 then ViewAngleInc = -ViewAngleInc
			endif
			if HeightAnim = 1 then
				#				print "HeightAnim checked"
				Height = Height + HeightInc
				if Height < Height_min or Height > Height_max then HeightInc = -HeightInc
				#				print "height= :";height
			endif
			if FunctionAnim = 1 then
				#				print "FunctionAnim checked"
				Func = Func + FuncInc
				if Func < Funct_min or Func > Funct_max then FuncInc = -FuncInc
				#				print "Func = ";Func;"   funcinc = ";FuncInc
			endif
			#			print "single1"
			gosub DrawFunction
print mousey
			if mousey > b_reset_locy and mousey < (b_reset_locy + b_reset_height) then
			print "here"
				if clickb=1 or mouseb = 1 then
					call button(b_reset_locx, b_reset_locy, b_reset_width, b_reset_height, b_reset_text$, b_reset_textsize, b_reset_offsetx, b_reset_offsety, 1)
					clickclear
					Anim = 0
					ViewAnim = 0
					HeightAnim = 0
					FunctionAnim = 0
					ViewAngle = 20
					ViewAngleInc = 1
					Height = 100: Height_min = 40 : Height_max = 300
					HeightInc = 2
					Func = 2: Funct_min = 2 : Funct_max = 6
					FuncInc = 0.1
					Persp = 0.5 : ycorr = 322
					call drawslider(sl_View_locx_start, sl_View_locy_start, sl_View_locx_end, sl_View_locy_end, sl_View_orient,0)
					call drawslider(sl_Height_locx_start, sl_Height_locy_start, sl_Height_locx_end, sl_Height_locy_end, sl_Height_orient,1)
					call drawslider(sl_Function_locx_start, sl_Function_locy_start, sl_Function_locx_end, sl_Function_locy_end, sl_Function_orient,2)
					spriteshow 0
					spriteshow 1
					spriteshow 2
					call checkbox(elements, ch_locx,  ch_locy_top, ch_locy_bot)
					check_state={0,0,0}
				endif
			endif
			
		else
			#				print "single2"
			gosub DrawFunction
		endif
	endif
end while

DrawFunction:
width=640
PerspectiveScale = Persp
ScreenCenterX = width/2 + 200
ScreenCenterY = 480 / 2 + ycorr
RoundOff = 1
Radian = 4 * atan(1) / 180
AngleCos = PerspectiveScale * cos(ViewAngle * Radian)
AngleSin = PerspectiveScale * sin(ViewAngle * Radian)
XStep = 1
YStep = 8
#	print Func
CoordinateScale = Func / 210
fastgraphics
# Horizon array used for hidden-line removal
DIM Horizon(1000)
FOR i = 0 TO 999
	Horizon[i] = 1000
NEXT i
color black
rect 170,150,810,630
d_main_startx=170
d_main_starty=150
d_main_width=810
d_main_height=630# Draw one graph line for each Y coordinate
color green
FOR GridY = -210 TO 210 STEP YStep
	FunctionY = GridY * CoordinateScale
	PreviousPointVisible = 0
	FOR GridX = -230 TO 230 STEP XStep
		FunctionX = GridX * CoordinateScale
		begin case
			case sp_Funct_array_shown = 0	# Function1
				call CalculateFunction1()
			case sp_Funct_array_shown = 1	# Function2
				call CalculateFunction2()
			case sp_Funct_array_shown = 2	# Function3
				call CalculateFunction3()
			case sp_Funct_array_shown = 3	# Function4
				call CalculateFunction4()
		end case
		# Convert the 3D point to screen coordinates
		ProjectedX = int(ScreenCenterX + GridX + AngleCos * GridY + RoundOff)
		ProjectedY = int(ScreenCenterY - AngleSin * GridY - FunctionZ + RoundOff)
		# Assume the point is hidden
		CurrentPointVisible = 0
		HorizonIndex = int(ProjectedX)
		# Check that the point lies within the screen
		IF HorizonIndex >= 170 AND HorizonIndex < 900 THEN
			# Draw only points above the current horizon
			IF ProjectedY <= Horizon[HorizonIndex] THEN
				CurrentPointVisible = 1
				Horizon[HorizonIndex] = ProjectedY
			ENDIF
		ENDIF
		# Draw a line only when both endpoints are visible
		IF GridX > -230 THEN
			IF PreviousPointVisible = 1 AND CurrentPointVisible = 1 THEN
				LINE (PreviousScreenX, PreviousScreenY, ProjectedX, ProjectedY)
			ENDIF
		ENDIF
		# Always advance to the current point
		PreviousScreenX = ProjectedX
		PreviousScreenY = ProjectedY
		PreviousPointVisible = CurrentPointVisible
	NEXT GridX
NEXT GridY
refresh
return

#CalculateFunctions
#*******************
subroutine CalculateFunction1()
	FunctionZ = Height * exp(-(FunctionX * FunctionX + FunctionY * FunctionY))
end subroutine

subroutine CalculateFunction2()
	R = sqr(FunctionX*FunctionX + FunctionY*FunctionY) * Radian
	FunctionZ = Height * (cos(R)- cos(3*R)/3 + cos(5*R)/5 - cos(7*R)/7)
end subroutine

subroutine CalculateFunction3()
	R = sqr(FunctionX*FunctionX + FunctionY*FunctionY) * Radian
	if R = 0 then
		FunctionZ = Height
	else
		FunctionZ = Height * sin(R) / R
	endif
end subroutine

subroutine CalculateFunction4()
	R = sqr(FunctionX*FunctionX + FunctionY*FunctionY) * Radian
	FunctionZ = Height * cos(R/16)
end subroutine






#****************************************
# Basic-256 Toolkit Subroutine Collection
#****************************************
#*********************************
# sub routine "Draw a button"
#*********************************
subroutine button(b_locx, b_locy, b_width, b_height, b_text$, b_textsize, b_offsetx, b_offsety, b_init)
	if b_init>0 then #draw pressed, wait, draw unpressed
		color darkgrey
		if b_width>b_height then
			half=(b_height)/2
		else
			half=(b_width)/2
		endif
		poly {b_locx, b_locy, b_locx, b_locy+b_height, b_locx +half, b_locy +half}
		poly {b_locx , b_locy , b_locx +half, b_locy +half, b_locx +b_width-half, b_locy +half, b_locx +b_width,b_locy }
		color rgb(200,200,200)
		poly {b_locx , b_locy +b_height, b_locx +half, b_locy +half, b_locx +b_width-half, b_locy +half, b_locx +b_width,b_locy +b_height}
		poly {b_locx +b_width-half, b_locy +half, b_locx +b_width, b_locy +b_height, b_locx +b_width, b_locy }
		color grey
		if b_height < 17 or b_width < 17 then
			rect b_locx  + 1, b_locy  + 1, b_width-2, b_height-2
		else
			if b_height < 25 or b_width < 25 then
				rect b_locx  + 2, b_locy  + 2, b_width-4, b_height-4
			else
				rect b_locx  + 4, b_locy  + 4, b_width-8, b_height-8
			endif
		endif
		color black
		font "Tahoma",b_textsize,100
		text b_locx+b_offsetx+2,b_locy+b_offsety+2,b_text$
		refresh
		pause 0.25
		color rgb(200,200,200)
		poly {b_locx, b_locy, b_locx, b_locy+b_height, b_locx +half, b_locy +half}
		poly {b_locx , b_locy , b_locx +half, b_locy +half, b_locx +b_width-half, b_locy +half, b_locx +b_width,b_locy }
		color darkgrey
		poly {b_locx , b_locy +b_height, b_locx +half, b_locy +half, b_locx +b_width-half, b_locy +half, b_locx +b_width,b_locy +b_height}
		poly {b_locx +b_width-half, b_locy +half, b_locx +b_width, b_locy +b_height, b_locx +b_width, b_locy }
		color grey
		if b_height < 17 or b_width < 17 then
			rect b_locx  + 1, b_locy  + 1, b_width-2, b_height-2
		else
			if b_height < 25 or b_width < 25 then
				rect b_locx  + 2, b_locy  + 2, b_width-4, b_height-4
			else
				rect b_locx  + 4, b_locy  + 4, b_width-8, b_height-8
			endif
		endif
		color black
		font "Tahoma",b_textsize,100
		text b_locx+b_offsetx,b_locy+b_offsety,b_text$
		refresh
	else #draw unpressed
		color rgb(200,200,200)
		if b_width>b_height then
			half=(b_height)/2
		else
			half=(b_width)/2
		endif
		poly {b_locx, b_locy, b_locx, b_locy+b_height, b_locx +half, b_locy +half}
		poly {b_locx , b_locy , b_locx +half, b_locy +half, b_locx +b_width-half, b_locy +half, b_locx +b_width,b_locy }
		color darkgrey
		poly {b_locx , b_locy +b_height, b_locx +half, b_locy +half, b_locx +b_width-half, b_locy +half, b_locx +b_width,b_locy +b_height}
		poly {b_locx +b_width-half, b_locy +half, b_locx +b_width, b_locy +b_height, b_locx +b_width, b_locy }
		color grey
		if b_height < 17 or b_width < 17 then
			rect b_locx  + 1, b_locy  + 1, b_width-2, b_height-2
		else
			if b_height < 25 or b_width < 25 then
				rect b_locx  + 2, b_locy  + 2, b_width-4, b_height-4
			else
				rect b_locx  + 4, b_locy  + 4, b_width-8, b_height-8
			endif
		endif
		color black
		font "Tahoma",b_textsize,100
		text b_locx+b_offsetx,b_locy+b_offsety,b_text$
		refresh
		pause 0.2
	end if
	refresh
end subroutine




#**********************************
# sub routine "Draw a grouping area"
#**********************************
# You are responsible for the size of the grouper element versus the size of the content
# Inputs are
#   x,y location of the upper left corner
#	g_locx  -  g_locy
#   height and width of the drawing element
#	g_width  -  g_height
#      Remark: Putting one of these to 0 or 1 gives you a nice horizontal/vertical separator
#   grouper label (a value of "" will remove the label)
#	g_label$
subroutine grouper(g_locx, g_locy, g_width, g_height, g_label$)
	#get background color
	backgr=pixel(g_locx+g_width-1,g_locy+g_height-1)
	color darkgrey
	line g_locx,g_locy,g_locx+g_width,g_locy
	line g_locx+g_width,g_locy,g_locx+g_width,g_locy+g_height
	line g_locx+g_width,g_locy+g_height,g_locx,g_locy+g_height
	line g_locx,g_locy+g_height,g_locx,g_locy
	color rgb(200,200,200)
	line g_locx+1,g_locy+1,g_locx+g_width-1, g_locy+1
	line g_locx+g_width+1, g_locy,g_locx+g_width+1,g_locy+g_height+1
	line g_locx+g_width+1,g_locy+g_height+1,g_locx,g_locy+g_height+1
	line g_locx+1,g_locy+1,g_locx+1,g_locy+g_height-1
	color backgr
	# if g_label$ has content, write it on the top left side of the grouper element
	if length(g_label$)>0 then
		cut=(length(g_label$))*8
		rect g_locx+10,g_locy-10,cut,20
		color black
		font "Tahoma",10,100
		text g_locx+15,g_locy-7,g_label$
	endif
	color black
	refresh
end subroutine
#******************************************
# sub routine "Draw a drawing element grid"
#******************************************
# You are responsible for the size of the drawing element versus the size of the canvas
# Inputs are
#   number of elements in the grid in x and in y direction
#	draw_elements_x  -  draw_elements_x
#   x,y location of the upper left corner
#	draw_locx  -  draw_locy
#   height and width of the drawing element. A 4 pixel border will be added outside to give a 3D look
#	draw_width  -  draw_height
#   spacing (offset) between the elements (=0 if only 1 element)
#	draw_offsetx  -  draw_offsety
#   black or white background (can easily be changed to give an exact color)
#	draw_color
subroutine drawing(draw_elements_x, draw_elements_y, draw_locx, draw_locy, draw_width,draw_height, draw_offsetx, draw_offsety, draw_color)
	draw_locx=draw_locx-4
	draw_locy=draw_locy-4
	for i=1 to draw_elements_x
		for j =1 to draw_elements_y
			widthfiller=draw_width+draw_offsetx+8
			heightfiller= draw_height+draw_offsety+8
			color darkgrey
			if draw_width>draw_height then
				half=(draw_height+8)/2
			else
				half=(draw_width+8)/2
			endif
			poly {draw_locx+((i-1)*widthfiller), draw_locy+((j-1)*heightfiller), draw_locx+((i-1)*widthfiller), draw_locy+((j-1)*heightfiller)+draw_height+8, draw_locx+((i-1)*widthfiller)+half, draw_locy+((j-1)*heightfiller)+half}
			poly {draw_locx+((i-1)*widthfiller), draw_locy+((j-1)*heightfiller), draw_locx+((i-1)*widthfiller)+half, draw_locy+((j-1)*heightfiller)+half, draw_locx+((i-1)*widthfiller)+draw_width+8-half, draw_locy+((j-1)*heightfiller)+half, draw_locx+((i-1)*widthfiller)+draw_width+8,draw_locy+((j-1)*heightfiller)}
			color rgb(200,200,200)
			poly {draw_locx+((i-1)*widthfiller), draw_locy+((j-1)*heightfiller)+draw_height+8, draw_locx+((i-1)*widthfiller)+half, draw_locy+((j-1)*heightfiller)+half, draw_locx+((i-1)*widthfiller)+draw_width+8-half, draw_locy+((j-1)*heightfiller)+half, draw_locx+((i-1)*widthfiller)+draw_width+8,draw_locy+((j-1)*heightfiller)+draw_height+8}
			poly {draw_locx+((i-1)*widthfiller)+draw_width+8-half, draw_locy+((j-1)*heightfiller)+half, draw_locx+((i-1)*widthfiller)+draw_width+8, draw_locy+((j-1)*heightfiller)+draw_height+8, draw_locx+((i-1)*widthfiller)+draw_width+8, draw_locy+((j-1)*heightfiller)}
			refresh
			if draw_color = 1 then
				color white
			else
				color black
			endif
			rect draw_locx+(i-1)*widthfiller + 4, draw_locy+(j-1)*heightfiller + 4, draw_width,draw_height
			# rect draw_locx+(i-1)*widthfiller,draw_locy+(j-1)*heightfiller, draw_width-draw_width* 2+2,draw_height-draw_height* 1.5
		next j
	next i
	refresh
end subroutine
#***************************************
# sub routine "Draw a slider"
#***************************************
# You are responsible for the
#	lenght of the slider (in pixels) to be adequate for amount of different values
#
# Inputs are
#   x,y location of the beginning of the slider
#       sl_locx_top
#       sl_locy_top
#   x,y location of the end of the slider
#       sl_locx_bot
#       sl_locy_bot
#   orientation of the sliders (horizontal=0 / vertical<>0)
#       sl_orient
#   index of slider knob
#       sprite
# don't forget to create and capture the slider knobs first like this:
#       color black
#       circle 160,160,7
#       color darkgrey
#       circle 160,160,6
#       color rgb(200,200,200)
#       circle 160,160,5
#       color white
#       circle 162,158,2
#       spritedim 3
#       spriteslice 0,153,153,15,15
#       spriteslice 1,153,153,15,15
#       spriteslice 2,153,153,15,15
subroutine drawslider(sl_locx_top, sl_locy_top, sl_locx_bot, sl_locy_bot, sl_orient, sprite)
	if sl_orient=1 then
		sl_lenght = (sl_locx_bot-sl_locx_top)
		color darkgrey
		line sl_locx_top,sl_locy_top, sl_locx_bot,sl_locy_bot
		line sl_locx_top,sl_locy_top+1, sl_locx_bot,sl_locy_bot+1
		line sl_locx_top,sl_locy_top+2, sl_locx_bot,sl_locy_bot+2
		poly {sl_locx_top-1, sl_locy_top,sl_locx_top-1, sl_locy_top+3,sl_locx_top-6, sl_locy_top+3}
		poly {sl_locx_bot+1, sl_locy_bot,sl_locx_bot+1, sl_locy_bot+3,sl_locx_bot+6, sl_locy_bot+3}
		#  poly
		color black
		line sl_locx_top,sl_locy_top+3, sl_locx_bot,sl_locy_bot+3
		line sl_locx_top,sl_locy_top+4, sl_locx_bot,sl_locy_bot+4
		color rgb(200,200,200)
		line sl_locx_top,sl_locy_top+5, sl_locx_bot,sl_locy_bot+5
		line sl_locx_top,sl_locy_top+6, sl_locx_bot,sl_locy_bot+6
		line sl_locx_top,sl_locy_top+7, sl_locx_bot,sl_locy_bot+7
		poly {sl_locx_top-1, sl_locy_top+4,sl_locx_top-1, sl_locy_top+7,sl_locx_top-6, sl_locy_top+4}
		poly {sl_locx_bot+1, sl_locy_bot+4,sl_locx_bot+1, sl_locy_bot+7,sl_locx_bot+6, sl_locy_bot+4}
		sl_posx = sl_locx_top
		sl_posy = sl_locy_top+5
	else
		sl_lenght = (sl_locy_bot-sl_locx_top)
		color darkgrey
		line sl_locx_top,sl_locy_top, sl_locx_bot,sl_locy_bot
		line sl_locx_top+1,sl_locy_top, sl_locx_bot+1,sl_locy_bot
		line sl_locx_top+2,sl_locy_top, sl_locx_bot+2,sl_locy_bot
		poly {sl_locx_top, sl_locy_top-1, sl_locx_top+3,sl_locy_top-1,sl_locx_top+3,sl_locy_top-6}
		poly {sl_locx_bot, sl_locy_bot+1, sl_locx_bot+3,sl_locy_bot+1,sl_locx_bot+3,sl_locy_bot+6}
		refresh
		color black
		line sl_locx_top+3,sl_locy_top, sl_locx_bot+3,sl_locy_bot
		line sl_locx_top+4,sl_locy_top, sl_locx_bot+4,sl_locy_bot
		refresh
		input mm
		color rgb(200,200,200)
		line sl_locx_top+5,sl_locy_top, sl_locx_bot+5,sl_locy_bot
		line sl_locx_top+6,sl_locy_top, sl_locx_bot+6,sl_locy_bot
		line sl_locx_top+7,sl_locy_top, sl_locx_bot+7,sl_locy_bot
		poly {sl_locx_top+4, sl_locy_top-1, sl_locx_top+7,sl_locy_top-1,sl_locx_top+4,sl_locy_top-6}
		poly {sl_locx_bot+4, sl_locy_bot+1, sl_locx_bot+7,sl_locy_bot+1,sl_locx_bot+4,sl_locy_bot+6}
		sl_posx = sl_locx_top+5
		sl_posy = sl_locy_top
		refresh
	end if
	spriteplace sprite,sl_posx,sl_posy
	spriteshow sprite
	refresh
end subroutine
#**********************************
# sub routine "Draw a checkbox"
#**********************************
# You are responsible for the placing of the checkbox element
# Inputs are
#   elements
#         number of checkboxes
#   x,y location of the upper left corner (checkboxes here are 12x12)
#	check_locx  -  check_locy
#   checkbox label
#	check_label$
#   checkbox state (whether it is on or off)
#         check_mark
#   Whether the checkbox needs to be just painted or changed as well
#         check_change
#
# Additionally you will need two global arrays for checkbox labels and states :
#	check_label$
#	check_state$
# You need to copy your local array in this global array.
subroutine checkbox(elements, ch_locx,  ch_locy_top, ch_locy_bot)
	if elements=1 then
		ch_spacing = 0
	else
		ch_spacing = (ch_locy_bot-ch_locy_top)/(elements-1)
	endif
	for i = 0 to (elements -1)
		color white
		rect ch_locx,ch_locy_top + (ch_spacing*i),12,12
		color darkgrey
		line ch_locx,ch_locy_top + (ch_spacing*i),ch_locx+11, ch_locy_top + (ch_spacing*i)
		line ch_locx,ch_locy_top + (ch_spacing*i),ch_locx,ch_locy_top + (ch_spacing*i)+11
		color black
		line ch_locx+1,ch_locy_top + (ch_spacing*i)+1,ch_locx+10, ch_locy_top + (ch_spacing*i)+1
		line ch_locx+1,ch_locy_top + (ch_spacing*i)+1,ch_locx+1, ch_locy_top + (ch_spacing*i)+10
		color grey
		line ch_locx+1,ch_locy_top + (ch_spacing*i)+11,ch_locx+11, ch_locy_top + (ch_spacing*i)+11
		line ch_locx+11, ch_locy_top + (ch_spacing*i)+1,ch_locx+11, ch_locy_top + (ch_spacing*i)+11
		color black
		font "Tahoma",10,100
		text ch_locx+20, ch_locy_top  + (ch_spacing*i)-4, check_label$[i]
	next i
	for i = 0 to (elements -1)
		if check_state[i]=1 then
			color black
			line ch_locx+3, ch_locy_top  + (ch_spacing*i)+6, ch_locx+6, ch_locy_top  + (ch_spacing*i)+9
			line ch_locx+3, ch_locy_top  + (ch_spacing*i)+5, ch_locx+6, ch_locy_top  + (ch_spacing*i)+8
			line ch_locx+3, ch_locy_top  + (ch_spacing*i)+4, ch_locx+6, ch_locy_top  + (ch_spacing*i)+8
			line ch_locx+6, ch_locy_top  + (ch_spacing*i)+9, ch_locx+12, ch_locy_top  + (ch_spacing*i)
			line ch_locx+6, ch_locy_top  + (ch_spacing*i)+8, ch_locx+12, ch_locy_top  + (ch_spacing*i)
			line ch_locx+6, ch_locy_top  + (ch_spacing*i)+7, ch_locx+12, ch_locy_top  + (ch_spacing*i)
		else
			color white
			rect ch_locx+2, ch_locy_top  + (ch_spacing*i)+2,6,6
		endif
		refresh
	next i
	refresh
end subroutine

#******************************************
# sub routine "Draw a spin entry button"
#******************************************
subroutine spinner(sp_color, sp_locx, sp_locy, sp_width, sp_heigth, sp_offsetx, sp_offsety, sp_insetx, sp_insety, sp_array, sp_shown, sp_max, sp_min, sp_inc)
	widthfiller=sp_offsetx
	heigthfiller= sp_offsety
	color darkgrey
	poly {sp_locx, sp_locy, sp_locx, sp_locy+sp_heigth, sp_locx+sp_heigth/2, sp_locy+sp_heigth/2}
	poly {sp_locx, sp_locy, sp_locx+sp_heigth/2, sp_locy+sp_heigth/2, sp_locx+sp_width-sp_heigth/2, sp_locy+sp_heigth/2, sp_locx+sp_width, sp_locy}

	color rgb(200,200,200)
	poly {sp_locx, sp_locy+sp_heigth, sp_locx+sp_heigth/2, sp_locy+sp_heigth/2, sp_locx+sp_width-sp_heigth/2, sp_locy+sp_heigth/2, sp_locx+sp_width, sp_locy+sp_heigth}
	poly {sp_locx+sp_width-sp_heigth/2, sp_locy+sp_heigth/2, sp_locx+sp_width, sp_locy+sp_heigth, sp_locx+sp_width, sp_locy}
	if sp_color = 1 then
		color white
	else
		color grey
	endif
	rect sp_locx+(sp_width*sp_insetx), sp_locy+(sp_heigth*sp_insety), sp_width-sp_width*2*sp_insetx+2, sp_heigth-sp_heigth* 1.5*sp_insety

	color rgb(200,200,200)
	#Spin-up mini button
	sp_up_topleft_x = sp_locx+widthfiller+sp_width+sp_width/15
	sp_up_topleft_y = sp_locy+heigthfiller-2
	rect sp_up_topleft_x, sp_up_topleft_y ,sp_heigth ,sp_heigth/2
	#Spin-down mini button
	sp_up_botright_x = sp_locx+widthfiller+sp_width+sp_width/15
	sp_up_botright_y = sp_locy+heigthfiller+sp_heigth/2
	rect sp_up_botright_x, sp_up_botright_y, sp_heigth ,sp_heigth/2
	color darkgrey
	# upper mini button lower shadow line
	line sp_locx+widthfiller+sp_width+sp_width/15, sp_locy+heigthfiller-2+sp_heigth/2, sp_locx+widthfiller+sp_width+sp_width/15+sp_heigth, sp_locy+heigthfiller-2+sp_heigth/2
	line sp_locx+widthfiller+sp_width+sp_width/15, sp_locy+heigthfiller-3+sp_heigth/2, sp_locx+widthfiller+sp_width+sp_width/15+sp_heigth, sp_locy+heigthfiller-3+sp_heigth/2

	# lower mini button lower lower shadow line
	line sp_locx+widthfiller+sp_width+sp_width/15,sp_locy+heigthfiller+sp_heigth/2+2+sp_heigth/2,sp_locx+widthfiller+sp_width+sp_width/15+sp_heigth,sp_locy+heigthfiller+sp_heigth/2+2+sp_heigth/2
	line sp_locx+widthfiller+sp_width+sp_width/15,sp_locy+heigthfiller+sp_heigth/2+1+sp_heigth/2,sp_locx+widthfiller+sp_width+sp_width/15+sp_heigth,sp_locy+heigthfiller+sp_heigth/2+1+sp_heigth/2

	# upper mini button right shadow line
	line sp_locx+widthfiller+sp_width+sp_heigth+sp_width/15, sp_locy+heigthfiller-2, sp_locx+widthfiller+sp_width+sp_heigth+sp_width/15, sp_locy+heigthfiller-2+sp_heigth/2
	line sp_locx+widthfiller+sp_width+sp_heigth+sp_width/15+1, sp_locy+heigthfiller-1, sp_locx+widthfiller+sp_width+sp_heigth+sp_width/15+1, sp_locy+heigthfiller-2+sp_heigth/2

	#lower mini button right shadow line
	line sp_locx+widthfiller+sp_width+sp_heigth+sp_width/15, sp_locy+heigthfiller+sp_heigth/2+2, sp_locx+widthfiller+sp_width+sp_heigth+sp_width/15, sp_locy+heigthfiller+sp_heigth
	line sp_locx+widthfiller+sp_width+sp_heigth+sp_width/15+1, sp_locy+heigthfiller+sp_heigth/2+3, sp_locx+widthfiller+sp_width+sp_heigth+sp_width/15+1, sp_locy+heigthfiller+sp_heigth-1

	#Up arrow
	color rgb(100,100,100)
	poly { sp_locx+widthfiller+sp_width+sp_width/15+sp_heigth/4, sp_locy+heigthfiller+(sp_heigth/8*3)-2, sp_locx+widthfiller+sp_width+sp_width/15+sp_heigth/4*3, sp_locy+heigthfiller+(sp_heigth/8*3)-2, sp_locx+widthfiller+sp_width+sp_width/15+sp_heigth/4*2, sp_locy+heigthfiller+(sp_heigth/8)-2}
	#down Arrow
	poly { sp_locx+widthfiller+sp_width+sp_width/15+sp_heigth/4, sp_locy+heigthfiller+sp_heigth/2+(sp_heigth/8), sp_locx+widthfiller+sp_width+sp_width/15+sp_heigth/4*3, sp_locy+heigthfiller+sp_heigth/2+(sp_heigth/8), sp_locx+widthfiller+sp_width+sp_width/15+sp_heigth/4*2, sp_locy+heigthfiller+sp_heigth/2+(sp_heigth/8*3)}

	#initialize
	if sp_array=0 then
		color black
		font "Tahoma",sp_heigth/2,10
		text sp_locx+sp_width/5,sp_locy+3,sp_shown
	else
		color black
		font "Tahoma",sp_heigth/2,10
		text sp_locx+10,sp_locy+3,sp_array_list$[sp_shown]
	endif
	refresh
end subroutine