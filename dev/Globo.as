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
	import flash.display.Bitmap;
	import flash.display.PixelSnapping;
	
	public class Globo extends MovieClip {

		public const ESTADO_OFF:Number=0;
		public const ESTADO_ON:Number=1;
		public const ESTADO_WAIT:Number=2;
		public const ESTADO_PREON:Number=3;
		public var estado:Number=ESTADO_OFF;
		public var fondo:MovieClip=new MovieClip();
		private var t:Timer=null;
		private var offset:Rectangle=new Rectangle(0,0,100,100);
		private var textPos:Rectangle=new Rectangle(0,0,100,100);
		
		private var smooth:Number=0;
		private var dist:Number=0;
		public var id:Number=0;
		
		public var adornos:Vector.<Adorno>=new Vector.<Adorno>();
		
		public function Globo(tiempo:Number=1000) {
			// constructor code
			visible=false;
			t=new Timer(tiempo);
			t.addEventListener(TimerEvent.TIMER, timer);
			//this.removeChildren();
			this.addChild(fondo);
			this.setChildIndex(fondo,0);
		}
		
		public function setFondo(globoImagen:String=null, rect:Rectangle=null, textrect:Rectangle=null) {
			if (globoImagen!=null) {
				fondo.removeChildren();
				var gloader:Loader=new Loader();
				gloader.contentLoaderInfo.addEventListener(Event.COMPLETE,gloaderComplete);
				gloader.load(new URLRequest(globoImagen));
			}
			if (rect!=null) offset=rect;
			if (textrect!=null) textPos=textrect;
		}
		public function gloaderComplete(e:Event=null) {
			var f:DisplayObject=(e.target as LoaderInfo).content;
			fondo.addChild(f);
			f.scaleX=f.scaleY=0.5;
			f.x=-(f.width*0.5)+offset.x;
			f.y=-(f.height*0.5)+offset.y;
			f.width=offset.width;
			f.height=offset.height;
			var b:Bitmap=(f as Bitmap);
			if (b!=null) b.smoothing=true;
			var t:TextField=this.texto;
			t.width=f.width*(textPos.width*0.01);
			t.height=f.height*(textPos.height*0.01);
			t.x=f.x+textPos.x;
			t.y=f.y+textPos.y;
		}
		
		public function addAdorno(a:Adorno) {
			if (a!=null) {
				adornos.push(a);
			}
		}
		
		public function update(activo:Boolean=false) {
			switch(estado) {
				case ESTADO_OFF:
					if (activo) { // activar
						// solicitar nueva frase
						(this.texto as TextField).htmlText="<p>"+(this.root as Bocadillos).getNewTexto()+"</p>";
						this.id=(this.root as Bocadillos).getNewId();
						estado=this.ESTADO_PREON;
						t.reset();
						t.start();
						//(this.root as Bocadillos).logOn(this.id);
						//visible=true;
						//estado=this.ESTADO_ON;
						//adornosShow();
					}
				break;
				case ESTADO_ON:
					if (!activo) { // desactivar (inicio espera)
						t.reset();
						t.start();
						estado=this.ESTADO_WAIT;
					};
				break;
				case ESTADO_WAIT:
					if (activo) { // esperando para cerrar, vuelve a estar activo
						t.stop(); // cancelar timer
						estado=this.ESTADO_ON;
					} else updatePos(this.x, this.y); // permite flotar sus adornos
				break;
				case ESTADO_PREON:
					if (!activo) { // esperando para mostrar, se anula
						t.stop(); // cancelar timer
						estado=this.ESTADO_OFF;
					}
				break;
				default:
				break;
			}
		}
		
		public function timer(e:Event=null) {
			if (estado==this.ESTADO_WAIT) { // limite para ocultar
				t.stop();
				visible=false;
				estado=this.ESTADO_OFF;
				adornosHide();
				(this.root as Bocadillos).logOff(this.id);
			} else if (estado==this.ESTADO_PREON) { // limite antes de mostrar
				t.stop();
				visible=true;
				estado=this.ESTADO_ON;
				adornosShow();
				(this.root as Bocadillos).logOn(this.id);
			}
		}
		
		public function setSmooth(_smooth:Number=0, _dist:Number=0) {
			if (_dist<0) _dist=0;
			if (_smooth<0) _smooth=0;
			if (_smooth>=100) _smooth=99;
			dist=_dist;
			smooth=_smooth/100;
			
		}
		public function updatePos(_x:Number=0, _y:Number=0) {
			if (this.estado!=this.ESTADO_OFF) {
				// suavizar
				var currdist:Number=Math.abs(_x-x)+Math.abs(_y-y);
				if (currdist>dist) {
					this.x=(this.x*smooth)+(_x*(1-smooth));  // smooth=% of old position
					this.y=(this.y*smooth)+(_y*(1-smooth));  // smooth=% of old position
				} // else no min dist movement detected
			} else {
				// if off, es que se va a activar ahora... posicionar inmediatamente
				this.x=_x;
				this.y=_y;
			}
			adornosUpdate(_x,_y);
		}


		public function adornosShow() {
			//trace("adornos Show");
			for each (var a:Adorno in this.adornos) {
				a.visible=true;
			}
		}
		public function adornosHide() {
			//trace("adornos Hide");
			for each (var a:Adorno in this.adornos) {
				a.visible=false;
			}
		}
		public function adornosUpdate(_x:Number=0, _y:Number=0) {
			//trace("adornos Update");
			for each (var a:Adorno in this.adornos) {
				a.updatePos(_x,_y);
			}
		}

	}
	
}
