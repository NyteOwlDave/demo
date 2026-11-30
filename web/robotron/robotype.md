<head> <link rel="icon" href="./favicon.ico" /> </head>

<style>
@import url("http://dave-tower/style/arwen.css");
@import url("http://dave-tower/demo/web/robotron/robotron.css");
</style>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<style>
html, body {
	font-family : robotronfontelit;
	font-size   : x-large;
}
</style>

<style>
[contenteditable] {
	padding : 0.25ch;
}
[contenteditable]:not(:focus) {
	border : 1px solid transparent;
}
</style>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

[robo-store]:
<http://dave-omega/app/robotron/robodocs.html>
"Omega Edition"

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<h1 id="caption"> Robo-Type </h1>

----------------------------------------------------------------

<main id="content">
Type stuff here ...
</main>

----------------------------------------------------------------

# More Stuff

> [Robo-Editor](./editor.html)
> [Robo-Store][robo-store]
> [File System](./)

----------------------------------------------------------------

# Downloads

> [Robotron Theme](./robotron.css)
> [Robotron App](./robotron.js)
> [Google Apps](./google-apps.js)

----------------------------------------------------------------

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->


<script>
; doc = document
; doc . title = "RoboType"
</script>

<script>
function canedit( ge ) {
	ge . contentEditable = "true";
}
</script>

<script>
canedit( caption );
canedit( content );
</script>

