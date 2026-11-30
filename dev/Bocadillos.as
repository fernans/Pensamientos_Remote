package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.ui.Mouse;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.geom.ColorTransform;
	import flash.media.Camera;
    import flash.media.Video;

	import fl.motion.Color;
	import flash.display.BlendMode;
	import flash.events.MouseEvent;
	import flash.net.URLLoader;
	import flash.net.URLRequest;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	import flash.display.StageAlign;
	import flash.display.StageScaleMode;
	import flash.display.StageDisplayState;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.display.DisplayObject;
	CONFIG::DESKTOP{ 
		import flash.filesystem.File;
		import flash.filesystem.FileStream;
		import flash.filesystem.FileMode;
	}
	import flash.globalization.LocaleID;
	import flash.globalization.DateTimeFormatter;
	import flash.net.SharedObject;
	import com.greensock.TweenNano;
	import flash.text.TextField;
	import flash.net.Socket;
	import flash.events.ProgressEvent;
	
	public class Bocadillos extends MovieClip {
		
		var imagen:Bitmap=null;
		var camara:Camera;
		var video:Video;
		var colors:Array=new Array();
		var globos:Vector.<Globo>=new Vector.<Globo>();
		var frases:Array=new Array();
		var frasesSeguras:Array=new Array();
		var modoSeguro:Boolean=false;
		var teclaModoSeguro:String=null;
		var adornos:Vector.<Object>=new Vector.<Object>();
		
		var camId:Number=0;
		var camW:Number=640;
		var camH:Number=480;
		var camFps:Number=30;
		var camArea:Boolean=true;
		var camOffsetX:Number=0;
		var camOffsetY:Number=0;
		var camScaleW:Number=1;
		var camScaleH:Number=1;
		var modeCalibration:Boolean=false;
		var textCalibration:TextField=new TextField();
		
		var modoFaces:Boolean=false;
		var serverUrl:String="localhost";
		var serverPort:Number=6789;
		var serverSendImage:Boolean=false;
		var server:Socket=null;
		var serverWaiting:Boolean=false;
		var facesList:Object=null;
		
		var globoImagen:String=null;
		var globoText:Rectangle=new Rectangle(0,0,100,100);
		var globoPos:Rectangle=new Rectangle(0,0,100,100);
		var globoSmooth:Number=0;
		var globoDist:Number=0;
		var tiempoGlobo:Number=1000;
		
		var showImagen:Boolean=false;
		var MAX_CANDIDATES:Number=5;
		var MAX_PLAYERS:Number=0;
		var MAX_GLOBOS:Number=Math.max(MAX_CANDIDATES,MAX_PLAYERS);
		var MODO_PLAYERS:Boolean=false;
		var offsetX:Number=0;
		var offsetY:Number=0;
		var cam_alt:Number=NaN;
		var cam_tilt:Number=NaN;
		
		var ratonSimul:Boolean=false;
		var ratonLastX:Number=-1;
		var ratonLastY:Number=-1;
		
		var moscas:Array=new Array();
		
		var mostrarVideos:Boolean=false;
		var estadoVideos:Boolean=false;
		var timerNadie:Timer=null;
		var timerNadieTiempo:Number=5000;
		var listaVideos:Array=new Array();
		
		// log
		public var idCount:Number=0;
		public var actives:Number=0;
		public var so:SharedObject;
		
		// demo
		private var demoMode:Boolean=true;
		private var demo:MovieClip;
		
		
		public function Bocadillos() {
			// constructor code
			this.addEventListener(Event.ADDED_TO_STAGE, onPreInit);
			so=SharedObject.getLocal("count","/");
			if (!isNaN(so.data.count)) idCount=so.data.count;
		}
		
		public function appClosing(e:Event) {
		}
		
		public function onPreInit(e:Event) {
			registroOk(null);
			return;
			// Comprobar Registro
			import com.cubensis.registro.PanelRegistro;
			var pr:PanelRegistro=new PanelRegistro(); // sin dias limite (limite dias, dejar mouseVisible a la salida, autoRemoveChild)
			pr.addEventListener(Event.COMPLETE, this.registroOk);
			this.addChild(pr);
		}
		
		public function registroOk(e:Event=null) {
			var config:URLLoader=new URLLoader();
			config.addEventListener(Event.COMPLETE, parseXml);
			config.load(new URLRequest("config.xml"));
		}
		
		public function parseXml(e:Event) {
			var doc:XMLDocument=new XMLDocument((e.target as URLLoader).data);
			var node:XMLNode=doc.firstChild;
			if (node!=null && node.localName.toLocaleLowerCase()=="config") node=node.firstChild;
			while (node!=null) {
				if (node.localName!=null) {
					if (node.localName.toLocaleLowerCase()=="camera") {
						if (!isNaN(Number(node.attributes.id))) camId=Number(node.attributes.id);
						if (!isNaN(Number(node.attributes.w))) camW=Number(node.attributes.w);
						if (!isNaN(Number(node.attributes.h))) camH=Number(node.attributes.h);
						if (!isNaN(Number(node.attributes.fps))) camFps=Number(node.attributes.fps);
						if (node.attributes.area!=null) camArea=(String(node.attributes.area).toLocaleLowerCase()=="true");
					}
					if (node.localName.toLocaleLowerCase()=="calibration") {
						if (!isNaN(Number(node.attributes.w))) this.camScaleW=Number(node.attributes.w);
						if (!isNaN(Number(node.attributes.h))) this.camScaleH=Number(node.attributes.h);
						if (!isNaN(Number(node.attributes.x))) this.camOffsetX=Number(node.attributes.x);
						if (!isNaN(Number(node.attributes.y))) this.camOffsetY=Number(node.attributes.y);
					}
					if (node.localName.toLocaleLowerCase()=="server") {
						modoFaces=true; // no usar D-Imager
						if (node.attributes.url!=null) this.serverUrl=node.attributes.url;
						if (!isNaN(Number(node.attributes.port))) this.serverPort=Number(node.attributes.port);
						if (node.attributes.sendImage!=null) this.serverSendImage=(String(node.attributes.sendImage).toLocaleLowerCase()=="true");
					}
					if (node.localName.toLocaleLowerCase()=="metodo") {
						var defaultMax:Number=5;
						if (!isNaN(Number(node.attributes.max))) defaultMax=Number(node.attributes.max);
						var defaultPlayers:Boolean=true;
						if (String(node.attributes.siluetas).toLocaleLowerCase()=="true") defaultPlayers=false;
						MODO_PLAYERS=defaultPlayers;
						if (defaultPlayers) {
							MAX_PLAYERS=defaultMax;
							MAX_CANDIDATES=defaultMax;
						} else {
							MAX_PLAYERS=0;
							MAX_CANDIDATES=defaultMax;
						}
						MAX_GLOBOS=Math.max(MAX_CANDIDATES,MAX_PLAYERS);
						if (!isNaN(Number(node.attributes.x))) offsetX=Number(node.attributes.x);
						if (!isNaN(Number(node.attributes.y))) offsetY=Number(node.attributes.y);
						if (!isNaN(Number(node.attributes.tiempo))) tiempoGlobo=Number(node.attributes.tiempo)*1000;
						if (!isNaN(Number(node.attributes.cam_alt))) cam_alt=Number(node.attributes.cam_alt);
						if (!isNaN(Number(node.attributes.cam_tilt))) cam_tilt=Number(node.attributes.cam_tilt);
					}
					if (node.localName.toLocaleLowerCase()=="suavizado") {
						if (!isNaN(Number(node.attributes.dist))) globoDist=Number(node.attributes.dist);
						if (!isNaN(Number(node.attributes.value))) globoSmooth=Number(node.attributes.value);
					}
					if (node.localName.toLocaleLowerCase()=="frases") {
						globoImagen=node.attributes.imagen;
						if (!isNaN(Number(node.attributes.x))) globoPos.x=Number(node.attributes.x);
						if (!isNaN(Number(node.attributes.y))) globoPos.y=Number(node.attributes.y);
						if (!isNaN(Number(node.attributes.w))) globoPos.width=Number(node.attributes.w);
						if (!isNaN(Number(node.attributes.h))) globoPos.height=Number(node.attributes.h);
						if (!isNaN(Number(node.attributes.textx))) globoText.x=Number(node.attributes.textx);
						if (!isNaN(Number(node.attributes.texty))) globoText.y=Number(node.attributes.texty);
						if (!isNaN(Number(node.attributes.textw))) globoText.width=Number(node.attributes.textw);
						if (!isNaN(Number(node.attributes.texth))) globoText.height=Number(node.attributes.texth);
						var nodeFrase:XMLNode=node.firstChild;
						while (nodeFrase!=null) {
							if (nodeFrase.localName!=null && nodeFrase.localName.toLocaleLowerCase()=="frase") {
								var fr:String=nodeFrase.childNodes.join("");
								if (fr.length>0) frases.push(fr);
							}
							nodeFrase=nodeFrase.nextSibling;
						}
					}
					if (node.localName.toLocaleLowerCase()=="frasesseguras") {
						if (node.attributes.tecla!=null) this.teclaModoSeguro=String(node.attributes.tecla).toLocaleLowerCase();
						var nodeFraseS:XMLNode=node.firstChild;
						while (nodeFraseS!=null) {
							if (nodeFraseS.localName!=null && nodeFraseS.localName.toLocaleLowerCase()=="frase") {
								var frs:String=nodeFraseS.childNodes.join("");
								if (frs.length>0) frasesSeguras.push(frs);
							}
							nodeFraseS=nodeFraseS.nextSibling;
						}
					}
					if (node.localName.toLocaleLowerCase()=="adornos") {
						var nodeAdorno:XMLNode=node.firstChild;
						while (nodeAdorno!=null) {
							if (nodeAdorno.localName!=null && nodeAdorno.localName.toLocaleLowerCase()=="adorno") {
								var offset:Rectangle=new Rectangle(0,0,100,100);
								var img:String=nodeAdorno.attributes.imagen;
								if (!isNaN(Number(nodeAdorno.attributes.x))) offset.x=Number(nodeAdorno.attributes.x);
								if (!isNaN(Number(nodeAdorno.attributes.y))) offset.y=Number(nodeAdorno.attributes.y);
								if (!isNaN(Number(nodeAdorno.attributes.w))) offset.width=Number(nodeAdorno.attributes.w);
								if (!isNaN(Number(nodeAdorno.attributes.h))) offset.height=Number(nodeAdorno.attributes.h);
								var smooth:Number=0;
								if (!isNaN(Number(nodeAdorno.attributes.value))) smooth=Number(nodeAdorno.attributes.value);
								
								var o:Object=new Object();
								o.img=img;
								o.offset=offset;
								o.smooth=smooth;
								adornos.push(o);
							}
							nodeAdorno=nodeAdorno.nextSibling;
						}
					}
					
					if (node.localName.toLocaleLowerCase()=="videos") {
						mostrarVideos=true; // si E la etiqueta "videos"... se mostraran
						if (!isNaN(Number(node.attributes.tiempo))) timerNadieTiempo=Number(node.attributes.tiempo)*1000;
						var nodeVideo:XMLNode=node.firstChild;
						while (nodeVideo!=null) {
							if (nodeVideo.localName!=null && nodeVideo.localName.toLocaleLowerCase()=="video") {
								var url:String=nodeVideo.attributes.url;
								if (url!=null) {
									listaVideos.push(url)
								}
							}
							nodeVideo=nodeVideo.nextSibling;
						}
					}
					if (node.localName.toLocaleLowerCase()=="mosca") {
						if (node.attributes.imagen!=null) moscas.push(node.attributes.imagen);
					}
				} // node name not null
				node=node.nextSibling;
			}
			onInit(null);
		}
		
		public function onInit(e:Event) {
			stage.align=StageAlign.TOP_LEFT;
			stage.scaleMode=StageScaleMode.NO_BORDER; // escala proporcional (comiendose area)
			//stage.scaleMode=StageScaleMode.EXACT_FIT; // escala non-proportional
			//CONFIG::DESKTOP{ stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE; }
			Mouse.hide();
			
			stage.addEventListener(KeyboardEvent.KEY_DOWN, key);
			this.addEventListener(Event.ENTER_FRAME, frame);
			
			stage.addEventListener(MouseEvent.MOUSE_DOWN, mouseDown);
			stage.addEventListener(MouseEvent.MOUSE_UP, mouseUp);
			stage.addEventListener(MouseEvent.MOUSE_MOVE, mouseMove);
			
			if (!this.modoFaces) {
				// DImagen Init
				trace("not on Mode Faces");
			} else {
				// Server connection (to Detect Faces)
				trace("modo server ("+this.serverUrl+":"+this.serverPort+":"+this.serverSendImage+")");
				server=new Socket();
				server.connect(serverUrl,serverPort);
				server.addEventListener(ProgressEvent.SOCKET_DATA, serverIn);
			}
			
			// colores para candidatos
			for (var i:int=0;i<MAX_GLOBOS;i++) {
				colors.push(new Color(Math.random(),Math.random(),Math.random()));
			}
			
			// video init
            camara = Camera.getCamera(camId.toString());
			if (camara!=null) {
				camara.setMode(camW, camH, camFps, camArea); // 640x480 1024x768
				trace("camara ("+camId+") "+camara.width+"x"+camara.height);
				video = new Video(camara.width, camara.height);
				video.width=stage.stageWidth; // ajustar al ancho
				video.scaleY=video.scaleX; // ampliar manteniendo proporciones
				video.scaleX*=-1; // mirror horizontal
				video.x+=video.width; // desplazar alinear a derecha
				video.attachCamera(camara);
				addChild(video);
			}
			
			// dimager image (optional)
			imagen=new Bitmap();
			imagen.scaleX=imagen.scaleY=8; // Stage.width(640)/Dimager.width(160)
			this.addChild(imagen);
			imagen.visible=showImagen;

			// Globos
			for (var gi:int=0;gi<this.MAX_GLOBOS;gi++) {
				var g:Globo=new Globo(tiempoGlobo);
				g.setFondo(globoImagen, globoPos, globoText);
				g.setSmooth(globoSmooth, globoDist);
				// adornos (de cada globo)		
				for each (var o:Object in adornos) {
					var adorno:Adorno=new Adorno();
					adorno.setFondo(o.img,o.offset);
					adorno.setSmooth(o.smooth);
					g.addAdorno(adorno);
					this.addChild(adorno);
				}
				globos.push(g);
				this.addChild(g);
			}

			
			if (mostrarVideos) {
				timerNadie=new Timer(timerNadieTiempo);
				timerNadie.addEventListener(TimerEvent.TIMER, timerNadieComplete);
			}
			
			// Moscas
			for (var mi:int=0;mi<this.moscas.length;mi++) {
				var moscaurl:String=moscas[mi] as String;
				if (moscaurl!=null) {
					var moscaLoader:Loader=new Loader();
					moscaLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, moscaScale);
					moscaLoader.load(new URLRequest(moscaurl));
					this.addChild(moscaLoader);
				}
			}
			
			// demo
			if (this.demoMode) {
				demo=new Demo();
				demo.x=stage.stageWidth*0.5;
				demo.y=stage.stageHeight*0.5;
				this.addChild(demo);
			}
			
		}
		
		public function moscaScale(e:Event) {
			var li:LoaderInfo=(e.target as LoaderInfo);
			if (li!=null) {
				var l:Loader=li.loader;
				if (l!=null) {
					var c:DisplayObject=l.content;
					if (c!=null) {
						c.width=stage.stageWidth;
						c.height=stage.stageHeight;
						var b:Bitmap=(c as Bitmap);
						if (b!=null) b.smoothing=true;
					}
				}
			}
		}
		
		public function key(e:KeyboardEvent) {
			if (e.keyCode==Keyboard.SPACE) {
				if (e.ctrlKey) {
					this.modeCalibration=!this.modeCalibration;
					showImagen=this.modeCalibration;
					imagen.visible=showImagen;
					if (this.modeCalibration) {
						// entrar
						this.addChild(this.textCalibration);
					} else {
						// salir
						this.removeChild(this.textCalibration);
					}
				} else {
					showImagen=!showImagen;
					imagen.visible=showImagen;
				}
			}
			if (this.modeCalibration) {
				var step:Number=0.1;
				if (e.shiftKey) step=step*0.1; // precision
				if (e.ctrlKey) { // offset
					step=step*100; // precision (10..1)
					if (e.keyCode==Keyboard.RIGHT) this.camOffsetX+=step;
					if (e.keyCode==Keyboard.LEFT) this.camOffsetX-=step;
					if (e.keyCode==Keyboard.DOWN) this.camOffsetY+=step;
					if (e.keyCode==Keyboard.UP) this.camOffsetY-=step;
				} else { // scale
					if (e.keyCode==Keyboard.RIGHT) this.camScaleW+=step;
					if (e.keyCode==Keyboard.LEFT) this.camScaleW-=step;
					if (e.keyCode==Keyboard.DOWN) this.camScaleH+=step;
					if (e.keyCode==Keyboard.UP) this.camScaleH-=step;
				}
				showTextCalibration();
			}
			if (e.keyCode==Keyboard.BACKSPACE && e.ctrlKey) {
				// reiniciar cuenta
				so.data.count=0; idCount=0;
				so.flush();
			}
			/*
				if (e.keyCode==Keyboard.ESCAPE) {
					 stage.nativeWindow.close();
				}
			//*/
			if (this.teclaModoSeguro!=null && e.charCode==this.teclaModoSeguro.charCodeAt()) {
				// cambiar modo seguro
				this.modoSeguro=!this.modoSeguro;
				trace("cambio modo seguro:"+this.modoSeguro);
				// mostrar destello
				var sign:MovieClip;
				sign=((this.modoSeguro)?(new signOn()):(new signOff()));
				sign.alpha=1;
				this.addChild(sign);
				TweenNano.to(sign,1,{alpha:0, onComplete:this.removeChild, onCompleteParams:[sign]});
			}
		}
		
		public function showTextCalibration() {
			this.textCalibration.text="W:"+this.camScaleW.toFixed(2)+"   H:"+this.camScaleH.toFixed(2);
			this.textCalibration.text=this.textCalibration.text+"\nX:"+this.camOffsetX.toFixed(0)+"   Y:"+this.camOffsetY.toFixed(0);
		}
		
		public var serverBuffer:String="";
		public function serverIn(e:ProgressEvent=null) {
			while (server.bytesAvailable) {
				var byte:int=server.readByte();
				if (byte!='\n'.charCodeAt()) serverBuffer=serverBuffer+String.fromCharCode(byte);
				else {
					// process response
					trace("from server: "+serverBuffer);
					// fill facesList
					facesList=JSON.parse(serverBuffer);
					// clean up server buffer
					serverBuffer="";
					serverWaiting=false;
				}
			}
		}
		
		public function getFace(id:int):Object {
			if (facesList!=null && facesList.faces!=null) {
				for (var i:int=0;i<facesList.faces.length;i++) {
					var face:Object=(facesList.faces[i] as Object);
					if (face!=null && face.id!=null && face.id==id) return face;
				}
			}
			return null;
		}
		public function getFaceWidth():Number {
			if (facesList!=null && facesList.width!=null) return facesList.width;
			else return 0;
		}
		public function getFaceHeight():Number {
			if (facesList!=null && facesList.width!=null) return facesList.width;
			else return 0;
		}
		public var serverbitmap:BitmapData=null;
		
		public function frame(e:Event) {
			// capture frame
			if (this.modoFaces) { // modo server
				if (server.connected && !this.serverWaiting) {
					if (serverSendImage) {
						if (serverbitmap==null) {
							server.writeUTFBytes("setw\r"+Math.abs(video.width/video.scaleX)+"\r");
							server.writeUTFBytes("seth\r"+Math.abs(video.height/video.scaleY)+"\r");
							trace(video.width/video.scaleX,video.height/video.scaleY);
							serverbitmap=new BitmapData(Math.abs(video.width/video.scaleX),Math.abs(video.height/video.scaleY));
						}
						serverbitmap.draw(video);
						var bits:Vector.<uint>=serverbitmap.getVector(serverbitmap.rect);
						if (bits.length>0) {
							trace("Sendin image: ("+serverbitmap.width+"x"+serverbitmap.height+") "+(serverbitmap.width*serverbitmap.height*4)+"="+bits.length);
							server.writeUTFBytes("image\r");
							var bit:uint, br:int, bg:int, bb:int;
							for (var po:uint=0;po<bits.length;po++) {
								bit=bits[po]; // ARGB
								bb=(bit&0xFF);
									bit>>=8; // ARG
								bg=(bit&0xFF);
									bit>>=8; // AR
								br=(bit&0xFF);
								server.writeByte(bb); //B
								server.writeByte(bg); //G<--
								server.writeByte(br); //R
							}
							server.flush();
							trace("sended");
						}
						//serverbitmap.dispose();
					}
					// query detected faces list
					server.writeUTFBytes("list\r");
					server.flush();
					serverWaiting=true;
				}
			} else { // modo D-Imager
			}
			
			var hayAlguien:Boolean=false;
			
			var g:Globo=null;
			if (this.modoFaces) {	// server faces
				for (var s:int=0;s<this.MAX_GLOBOS;s++) {
					g=globos[s];
					if (g!=null) {
						var spos:Object=getFace(s);
						if (spos==null) { // si no existe face id para este globo
							// candidato inactivo
							g.update(false);
						} else { // activo
							// usar posicion
							if (ratonSimul && s==(MAX_GLOBOS-1)) {
								spos=new Object();
								spos.x=(ratonLastX*160/stage.stageWidth);
								spos.y=(ratonLastY*120/stage.stageHeight);
								spos.width=0; spos.height=0;
							}
							// adaptar coordenadas a pantalla
							if (spos!=null) {
								var sgx:Number=stage.stageWidth-((spos.x+spos.width*0.5)*stage.stageWidth/getFaceWidth())+offsetX;
								var sgy:Number=((spos.y+spos.height*0.5)*stage.stageWidth/getFaceHeight())+offsetY;
								sgx=sgx*this.camScaleW+this.camOffsetX;
								sgy=sgy*this.camScaleH+this.camOffsetY;
								g.updatePos(sgx,sgy);
							}
							// candidato activo
							g.update(true);
							hayAlguien=true;
						} // activo
					} // existe globo
				} // por cada globo
			} else if (!MODO_PLAYERS) { // D-Imager Candidatos
				// MODO CANDIDATOS
				for (var c:int=0;c<this.MAX_GLOBOS;c++) {
					g=globos[c];
					if (g!=null) {
						var gb:BitmapData=null;
						if (gb==null && (!(ratonSimul && c==(MAX_GLOBOS-1))) ) {
							// no visible pixels
							// candidato inactivo
							g.update(false);
						} else {
							// buscar posicion
							var bounds:Rectangle;
							if (ratonSimul && c==(MAX_GLOBOS-1)) {
								bounds=new Rectangle((ratonLastX*160/stage.stageWidth),(ratonLastY*120/stage.stageHeight),0,0);
								//bounds=new Rectangle(ratonLastX/imagen.scaleX,ratonLastY/imagen.scaleY,0,0);
							} else bounds=gb.getColorBoundsRect(0xFF000000, 0x00000000, false);
							var cgx:Number=((bounds.x+bounds.width*0.5)*imagen.scaleX)+offsetX;
							var cgy:Number=(bounds.top*imagen.scaleY)+offsetY;
							cgx=cgx*this.camScaleW+this.camOffsetX;
							cgy=cgy*this.camScaleH+this.camOffsetY;
							g.updatePos(cgx,cgy);
							// candidato activo
							g.update(true);
							hayAlguien=true;
						} // activo
					} // existe globo
				} // por cada globo
			} else { // D-Imager Players
				// MODO PLAYERS
				for (var p:int=0;p<this.MAX_GLOBOS;p++) {
					g=globos[p];
					if (g!=null) {
						if ((!(ratonSimul && p==(MAX_GLOBOS-1))) ) {
							g.update(false);
						} else {
							// buscar posicion
							var pos:Object=null
							if (ratonSimul && p==(MAX_GLOBOS-1)) {
								pos=new Object();
								pos.x=(ratonLastX*160/stage.stageWidth);
								pos.y=(ratonLastY*120/stage.stageHeight);
							} else {
							}
							if (pos!=null) {
								var pgx:Number=((160-pos.x)*imagen.scaleX)+offsetX;
								var pgy:Number=(pos.y*imagen.scaleY)+offsetY;
								pgx=pgx*this.camScaleW+this.camOffsetX;
								pgy=pgy*this.camScaleH+this.camOffsetY;
								g.updatePos(pgx,pgy);
							}
							// candidato activo
							g.update(true);
							hayAlguien=true;
						} // activo
					} // existe globo
				} // por cada globo
			} // modo D-imager Players
			
			// mostrar videos (cuando no hay nadie)
			if (mostrarVideos) {
				if (hayAlguien) {
					if (estadoVideos) {
						// salir de videos (volver a camara)
						estadoVideos=false;
						video.visible=true;
						imagen.visible=showImagen;
					} else timerNadie.stop();
				} else {
					if (!timerNadie.running) {
						// no hay nadie... esperar a entrar en videos
						timerNadie.reset();
						timerNadie.start();
					}
				}
			}
			
		} // frame
		
		public function getNewTexto():String {
			if (this.modoSeguro && this.frasesSeguras.length>0) {
				var rs:Number=Math.floor(Math.random()*frasesSeguras.length);
				return (frasesSeguras[rs] as String);
			} else {
				var r:Number=Math.floor(Math.random()*frases.length);
				return (frases[r] as String);
			}
		}
		
		public function mouseDown(e:MouseEvent) {
			ratonSimul=true;
			mouseMove(e);
		}
		public function mouseUp(e:MouseEvent) {
			ratonSimul=false;
		}
		public function mouseMove(e:MouseEvent) {
			if (ratonSimul) {
				ratonLastX=e.stageX;
				ratonLastY=e.stageY;
			}
		}
		
		public function timerNadieComplete(e:Event=null) {
			if (!this.estadoVideos) {
				// entrar en videos
				this.estadoVideos=true;
				imagen.visible=false;
				video.visible=false;
			}
			timerNadie.reset();
			timerNadie.stop();
		}
		
		public function logOn(id:Number=NaN) {
			if (!isNaN(id)) {
				actives++;
				log("ENTER id:"+id+" (actives:"+actives+")");
			}
		}
		
		public function logOff(id:Number=NaN) {
			if (!isNaN(id)) {
				actives--;
				log("LEAVE id:"+id+" (actives:"+actives+")");
			}
		}
		
		public function getNewId():Number {
			idCount++;
			// guardar cuenta
			so.data.count=idCount;
			so.flush();
			return idCount;
		}
		
		public function log (text : String, clear : Boolean = false) : void
		{
			/*
				var file : File = File.documentsDirectory.resolvePath("Bocadillos_stadistics.log");
				//var file : File = File.desktopDirectory.resolvePath("Stadistics.log");
				var fileMode : String = (clear ? FileMode.WRITE : FileMode.APPEND);
			
				var fileStream : FileStream = new FileStream ();
				fileStream.open (file, fileMode);
			
				var date:Date=new Date();
				var dateformat:DateTimeFormatter=new DateTimeFormatter(LocaleID.DEFAULT,"short");
				var dateString:String=dateformat.format(date);
				
				fileStream.writeMultiByte (dateString+" >> "+text + "\r\n", File.systemCharset);
				fileStream.close ();
			//*/
		} 
		
	} // class
} // package
