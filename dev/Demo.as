package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	
	
	public class Demo extends MovieClip {
		
		public var vx:Number=5;
		public var vy:Number=5;
		
		public function Demo() {
			// constructor code
			addEventListener(Event.ENTER_FRAME, frame);
		}
		
		public function frame(e:Event) {
			x+=vx;
			y+=vy;
			if (((x+width*0.5)>=stage.stageWidth) || ((x-width*0.5)<=0)) vx*=-1;
			if (((y+height*0.5)>=stage.stageHeight) || ((y-height*0.5)<=0)) vy*=-1;
		}
		
	}
	
}
