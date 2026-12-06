// title: Angkor Wat al amanecer
// El sol sale despacio detrás de las cinco torres de Angkor Wat; el templo y las
// palmeras se reflejan en el estanque, donde flotan nenúfares y lotos.

float soft(float d){ return smoothstep(.004, -.004, d); }

// lotus-bud tower with stacked tiers, base at b
float bud(vec2 p, vec2 b, float h, float w){
  vec2 q = p - b;
  float y = clamp(q.y/h, 0., 1.);
  float width = w*(1. - pow(y, 1.6))*(.92 + .08*step(.5, fract(y*9.)));
  return max(abs(q.x) - width, max(-q.y, q.y - h));
}

float palm(vec2 p, vec2 b, float h, float t){
  float sw = .01*sin(t*.7 + b.x*5.);
  vec2 top = b + vec2(.03 + sw, h);
  float d = sdSeg(p, b, top) - .006;
  for (int i = 0; i < 6; i++){
    float a = float(i)/6.*PI + .2 + .05*sin(t + float(i));
    vec2 tip = top + vec2(cos(a), sin(a)*.5 - .25)*.09;
    d = min(d, sdSeg(p, top, tip) - .007*(1. - .5*length(p - top)/.09));
  }
  return d;
}

vec3 above(vec2 p, float t, vec2 cell){
  float hz = .36;
  float rise = .5 - .5*cos(t*TAU/120.);
  vec3 col = mix(vec3(1., .66, .45), vec3(.42, .38, .62), smoothstep(hz, 1., p.y));
  vec2 sunP = vec2(.0, hz + .08 + .3*rise);
  float sd = length(p - sunP);
  col += vec3(1., .6, .35) * exp(-sd*3.5) * .55;
  col = mix(col, vec3(1., .9, .7), smoothstep(.06, .05, sd));
  float cl = fbm(vec2(p.x*1.4 + t*.01, p.y*6.));
  col = mix(col, vec3(1., .7, .6), smoothstep(.55, .8, cl) * smoothstep(hz + .1, .85, p.y) * .4);

  // forest line
  float trees = hz + .02 + .02*fbm(vec2(p.x*9., 1.));
  col = mix(col, vec3(.25, .16, .22), soft(p.y - trees));

  // the temple: long galleries and five towers (quincunx seen from the front)
  vec2 q = p - vec2(0., hz);
  float d = sdBox(q - vec2(0., .025), vec2(.5, .025));
  d = min(d, sdBox(q - vec2(0., .06), vec2(.34, .02)));
  d = min(d, bud(p, vec2(0., hz + .07), .30, .055));
  d = min(d, bud(p, vec2(-.16, hz + .07), .20, .042));
  d = min(d, bud(p, vec2(.16, hz + .07), .20, .042));
  d = min(d, bud(p, vec2(-.32, hz + .04), .15, .035));
  d = min(d, bud(p, vec2(.32, hz + .04), .15, .035));
  vec3 stone = mix(vec3(.20, .12, .18), vec3(.42, .26, .28), rise*.6);
  stone += vec3(.6, .35, .2) * exp(-length(p - sunP)*6.) * .4;             // rim glow
  col = mix(col, stone, soft(d));

  // palms on both sides
  float pd = min(palm(p, vec2(-.7, hz), .2, t), palm(p, vec2(-.58, hz), .15, t));
  pd = min(pd, min(palm(p, vec2(.62, hz), .22, t), palm(p, vec2(.78, hz), .16, t)));
  col = mix(col, vec3(.14, .09, .14), soft(pd));
  return col;
}

vec3 scene(vec2 p, float t, vec2 cell){
  float hz = .36;
  if (p.y >= hz) return above(p, t, cell);
  float depth = hz - p.y;
  vec2 r = vec2(p.x + .004*sin(p.y*160. + t*1.)*(.3 + depth*3.), 2.*hz - p.y);
  vec3 col = above(r, t, cell) * vec3(.85, .8, .88);
  col = mix(col, vec3(.25, .2, .3), smoothstep(0., .35, depth)*.45);
  col += sparkle(cell, t, .05, 2.) * exp(-abs(p.x)*5.) * .4;

  // water lilies, larger toward the viewer
  for (int i = 0; i < 14; i++){
    float fi = float(i);
    float z = .03 + .32*hash11(fi*1.3);
    vec2 c = vec2((hash11(fi*7.1) - .5)*uAspect*.95 + .01*sin(t*.2 + fi), hz - z);
    float s = .015 + z*.09;
    vec2 lq = p - c;
    float pad = sdEllipse(lq, vec2(s, s*.32));
    float notch = abs(atan(lq.y, lq.x/.32) - .3) - .25;
    pad = max(pad, -min(notch, 1.));
    col = mix(col, mix(vec3(.18, .30, .18), vec3(.35, .48, .26), smoothstep(-s*.3, s*.3, lq.y)), soft(pad));
    if (hash11(fi*3.7) > .55){
      float fl = sdEllipse(lq - vec2(s*.2, s*.3), vec2(s*.28, s*.3));
      col = mix(col, vec3(1., .62, .72), soft(fl));
    }
  }
  return col;
}
