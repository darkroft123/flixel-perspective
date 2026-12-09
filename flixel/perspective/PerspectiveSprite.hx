package flixel.perspective;

import flixel.math.FlxPoint;
import flixel.FlxG;
import flixel.util.FlxColor;
import flixel.system.FlxAssets.FlxGraphicAsset;
import flixel.perspective.PerspectiveShader;
import flixel.FlxSprite;
import flixel.perspective.IPerspectiveObject;

class PerspectiveSprite extends FlxSprite implements IPerspectiveSprite
{
	public static var gameDepth:Float = 720; // game dimensions: width * height * depth
	
	public var z(default, set):Float = 0;
	public var fov(default, set):Float = 90;
	public var angleX(default, set):Float = 0;
	public var angleY(default, set):Float = 0;
	public var originZ:flixel.math.FlxPoint3D = new flixel.math.FlxPoint3D();
	
	public var useGroupAngle(default, set):Bool = false;
	public var groupOrigin:FlxPoint = FlxPoint.get();
	public var groupAngles:FlxPoint = FlxPoint.get();
	public var groupZ(default, set):Float = 0;
	
	public var useDepthColor(default, set):Bool = false;
	public var depthColor(default, set):FlxColor = 0xFF000000;
	
	public function new(X:Float = 0, Y:Float = 0, Z:Float = 0, ?SimpleGraphic:FlxGraphicAsset)
	{
		super(X, Y, SimpleGraphic);
		shader = new PerspectiveShader();
		z = Z;
		fov = 90;
		angleX = 0;
		angleY = 0;
		useGroupAngle = false;
		centerZOrigin();
	}
	
	override public function makeGraphic(width:Int, height:Int, color:FlxColor = FlxColor.WHITE, unique:Bool = false, ?key:Null<String>):FlxSprite
	{
		super.makeGraphic(width, height, color, unique, key);
		centerZOrigin();
		return this;
	}
	
	override public function loadGraphic(graphic:FlxGraphicAsset, animated:Bool = false, frameWidth:Int = 0, frameHeight:Int = 0, unique:Bool = false,
			?key:Null<String>):FlxSprite
	{
		super.loadGraphic(graphic, animated, frameWidth, frameHeight, unique, key);
		centerZOrigin();
		return this;
	}
	
	override public function drawComplex(camera:FlxCamera)
	{
		var co = shader.data.centerOffset.value;
		co[0] = FlxG.width / 2 - originZ.x - x;
		co[1] = FlxG.height / 2 - originZ.y - y;
		co[2] = originZ.z / gameDepth;
		if (useGroupAngle)
		{
			var go = shader.data.groupOffset.value;
			go[0] = FlxG.width / 2 - groupOrigin.x;
			go[1] = FlxG.height / 2 - groupOrigin.y;
			var ga = shader.data.groupAngle.value;
			ga[0] = groupAngles.x;
			ga[1] = groupAngles.y;
		}
		super.drawComplex(camera);
	}
	
	// must update hitbox first when using makeGraphic, 0 means that the spr will rotate around itself
	public inline function centerZOrigin():Void
		originZ.setTo(frameWidth * scale.x / 2, frameHeight * scale.y / 2, 0);
		
	override public function updateHitbox():Void
	{
		super.updateHitbox();
		centerZOrigin();
	}
	
	public function set_z(z:Float):Float
	{
		this.shader.data.zCoord.value[0] = (z + groupZ) / gameDepth + 1;
		return this.z = z;
	}
	
	public function set_groupZ(z:Float):Float
	{
		this.shader.data.zCoord.value[0] = (this.z + z) / gameDepth + 1;
		return this.groupZ = z;
	}
	
	public function set_fov(fov:Float):Float
	{
		this.shader.data.fov.value[0] = fov * Math.PI / 180;
		return this.fov = fov;
	}
	
	public function set_angleX(angleX:Float):Float
	{
		this.shader.data.angleX.value[0] = angleX * Math.PI / 180;
		return this.angleX = angleX;
	}
	
	public function set_angleY(angleY:Float):Float
	{
		this.shader.data.angleY.value[0] = angleY * Math.PI / 180;
		return this.angleY = angleY;
	}
	
	public function set_useGroupAngle(v:Bool):Bool
	{
		shader.data.groupedAngle.value[0] = v;
		return this.useGroupAngle = v;
	}
	
	public function set_useDepthColor(useDepthColor:Bool):Bool
	{
		this.shader.data.useDepthColor.value[0] = useDepthColor;
		return this.useDepthColor = useDepthColor;
	}
	
	public function set_depthColor(depthColor:FlxColor):FlxColor
	{
		var dc = this.shader.data.depthColor.value;
		dc[0] = depthColor.redFloat;
		dc[1] = depthColor.greenFloat;
		dc[2] = depthColor.blueFloat;
		return this.depthColor = depthColor;
	}
}

interface IPerspectiveSprite extends flixel.FlxSprite.IFlxSprite extends flixel.perspective.IPerspectiveObject {}
