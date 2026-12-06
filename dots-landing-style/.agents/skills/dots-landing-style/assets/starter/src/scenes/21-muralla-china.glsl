// title: Gran Muralla al amanecer
// La muralla serpentea por las crestas con sus torres de vigía; ríos de niebla
// fluyen despacio entre los valles mientras el sol asoma y calienta las cumbres.

float soft(float d, float w){ return 1. - smoothstep(-w, w, d); }

float ridge(float x, float i){
  float s = i*7.31;
  float h = fbm(vec2(x*(1.1 + i*.35) + s, s*.5));
  // sharpen into crests
  float r = 1. - abs(noise(vec2(x*(2.2 + i*.4) + s*1.7, s)) - .5)*2.;
  return h*.7 + r*.25;
}

vec3 scene(vec2 p, float t, vec2 cell){
  vec3 low  = vec3(.98, .74, .58);   // peach dawn
  vec3 rose = vec3(.80, .58, .64);
  vec3 high = vec3(.36, .42, .58);   // slate blue
  vec3 col = mix(low, rose, smoothstep(.25, .55, p.y));
  col = mix(col, high, smoothstep(.5, 1., p.y));

  // sun rising very slowly, glow breathing
  vec2 sunP = vec2(-.35, .60 + .04*sin(t*.02));
  float sd = length(p - sunP);
  col += vec3(1., .8, .55)*exp(-sd*6.)*.45;
  col = mix(col, vec3(1., .95, .82), soft(sd - .045, .012));

  // soft high clouds
  float cl = fbm(vec2(p.x*1.4 - t*.006, p.y*5.));
  col = mix(col, vec3(1., .82, .78), smoothstep(.55, .8, cl)*smoothstep(.6, .9, p.y)*.35);

  // mountain layers, far to near
  for (int i = 0; i < 5; i++){
    float fi = float(i);
    float k = fi/4.;                                   // 0 far … 1 near
    float base = .50 - fi*.095;
    float amp  = .26 + fi*.05;
    float x = p.x + fi*1.3;
    float h = base + amp*(ridge(x, fi) - .35);
    vec3 mc = mix(vec3(.72, .58, .66), vec3(.16, .14, .22), pow(k, .8));
    // texture on slopes, lit from the sun side
    float tex = fbm(vec2(x*6., p.y*10. + fi));
    vec3 layer = mc*(.85 + .3*tex);
    float rim = smoothstep(.03, 0., h - p.y)*(1. - k*.6);
    layer += vec3(.35, .2, .1)*rim*smoothstep(.6, -.2, p.x - sunP.x)*.6;

    float m = soft(p.y - h, .004);
    // the wall rides the crest of layers 1 and 3, with watchtowers
    if (i == 2 || i == 3){
      float wh = .006 + .004*fi;                       // wall height
      float wall = soft(abs(p.y - (h + wh*.4)) - wh, .003);
      float sp = .30 + fi*.05;
      float tx = (floor(x/sp) + .5)*sp;
      float th = base + amp*(ridge(tx, fi) - .35);
      vec2 ts = vec2(.010 + fi*.004, .016 + fi*.006);
      float tower = soft(sdBox(vec2(x - tx, p.y - th - ts.y*.8), ts), .003);
      vec3 stone = mix(mc*1.5 + vec3(.1, .06, .03), vec3(.98, .76, .58), (1. - k*.6)*.55);
      float w = max(wall, tower);
      // sunward face of the stones is warm, a soft shadow line underneath
      layer = mix(layer*(1. - .3*soft(abs(p.y - h + .006) - .004, .004)), stone*(.92 + .16*tex), w);
      m = max(m, w);
    }
    col = mix(col, layer, m);

    // fog drifting along the valley in front of this layer
    float fz = base - .04 - amp*.15;
    float fog = fbm(vec2(p.x*1.8 + t*(.012 + fi*.004)*(mod(fi, 2.) < 1. ? 1. : -1.), p.y*9. - fi*3.));
    float band = exp(-pow((p.y - fz)/.05, 2.));
    col = mix(col, mix(vec3(1., .86, .8), rose, k*.5), smoothstep(.35, .75, fog)*band*.75);
  }

  // glints of dew catching the sun
  col += sparkle(cell, t, .003, 1.5)*vec3(1., .9, .7)*.35*step(.7, p.y);
  return col;
}
