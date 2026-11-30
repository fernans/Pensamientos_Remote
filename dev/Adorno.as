package  {
	
	import flash.display.MovieClip;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.events.Event;
	//import fl.text.TLFTextField;
	import flash.text.TextField;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.display.DisplayObject;
	import flash.net.URLRequest;
	import flash.geom.Rectangle;
	import flash.geom.Point;
	import flash.display.Bitmap;
	
	public class Adorno extends MovieClip {
		
		private var smooth:Number=0;
		private var offset:Rectangle=new Rectangle(0,0,100,100);
		
		public function Adorno() {
			// constructor code
			visible=false;
		}
		
		public function setFondo(globoImagen:String=null, rect:Rectangle=null) {
			if (globoImagen!=null) {
				this.removeChildren();
				var gloader:Loader=new Loader();
				gloader.contentLoaderInfo.addEventListener(Event.COMPLETE,gloaderComplete);
				gloader.load(new URLRequest(globoImagen));
			}
			if (rect!=null) offset=rect;
		}
		public function gloaderComplete(e:Event=null) {
			var fondo:DisplayObject=(e.target as LoaderInfo).content;
			this.addChild(fondo);
			var b:Bitmap=(fondo as Bitmap);
			if (b!=null) b.smoothing=true;
			fondo.x=-(fondo.width*0.5)+offset.x;
			fondo.y=-(fondo.height*0.5)+offset.y;
			fondo.width=offset.width;
			fondo.height=offset.height;
		}
		
		public function setSmooth(_smooth:Number=0) {
			if (_smooth<0) _smooth=0;
			if (_smooth>=100) _smooth=99;
			smooth=_smooth/100;
			
		}
		public function updatePos(_x:Number=0, _y:Number=0) {
			if (this.visible) {
				// suavizar
					this.x=(this.x*smooth)+(_x*(1-smooth));  // smooth=% of old position
					this.y=(this.y*smooth)+(_y*(1-smooth));  // smooth=% of old position
			} else {
				// if hide, es que se va a activar ahora... posicionar inmediatamente
				this.x=_x;
				this.y=_y;
			}
		}

	}
	
}
