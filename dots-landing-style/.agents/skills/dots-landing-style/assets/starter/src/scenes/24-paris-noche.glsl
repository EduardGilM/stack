// title: París de noche
// La torre Eiffel iluminada en dorado; cada pocos segundos estalla su destello
// de luces centelleantes, el faro de la cima barre el cielo y el Sena lo refleja.

float soft(float d, float w){ return 1. - smoothstep(-w, w, d); }

// x: coverage of the tower, y: 0..1 height along it
vec2 tower(vec2 p){
  float y0 = .30, H = .62;
  float u = (p.y - y0)/H;
  if (u < 0. || u > 1.) return vec2(0., u);
  float hw = .005 + .12*pow(1. - u, 3.);
  float m = soft(abs(p.x) - hw, .003);
  // the great arch between the legs
  float arch = soft(length(vec2(p.x/.065, u/.12)) - 1., .06)*step(u, .15);
  m *= 1. - arch;
  // openings between the two lower platforms
  // platforms stick out slightly
  m = max(m, soft(abs(u - .155) - .012, .004)*soft(abs(p.x) - hw - .012, .003));
  m = max(m, soft(abs(u - .37) - .009, .004)*soft(abs(p.x) - hw - .008, .003));
  // antenna
  m = max(m, soft(abs(p.x) - .002, .002)*step(u, 1.06));
  return vec2(m, u);
}

vec3 scene(vec2 p, float t, vec2 cell){
  float wl = .22;   // river bank
  vec3 col = mix(vec3(.10, .10, .22), vec3(.02, .03, .09), smoothstep(.2, 1., p.y));
  col += vec3(.25, .14, .10)*exp(-(p.y - wl)*6.)*.6;   // city glow on the horizon
  col += sparkle(cell, t, .02, 1.)*.35*smoothstep(.55, .9, p.y);
  // thin clouds lit from below
  float cl = fbm(vec2(p.x*1.3 - t*.008, p.y*4.));
  col = mix(col, vec3(.22, .16, .24), smoothstep(.55, .8, cl)*.5*smoothstep(.4, .7, p.y));

  vec2 q = p - vec2(.08, 0.);

  // beacon at the top sweeping round: a soft beam across the sky
  vec2 top = vec2(.08, .93);
  float ang = t*.6;
  vec2 dir = vec2(cos(ang), .08*sin(ang*.5));
  vec2 r = p - top;
  float along = dot(r, normalize(vec2(sign(dir.x), dir.y*0.)));
  float beam = exp(-pow(r.y/(.01 + .05*abs(r.x)), 2.))*smoothstep(0., .1, along)*exp(-abs(r.x)*1.2);
  col += vec3(1., .9, .65)*beam*abs(dir.x)*.35;
  col += vec3(1., .9, .7)*exp(-length(r)*30.)*.8;

  // city skyline (low, distant)
  float city = wl + .03 + .025*step(.5, hash11(floor(p.x*30.)))*hash11(floor(p.x*30.) + 4.) + .01*noise(vec2(p.x*50., 0.));
  float cm = soft(p.y - city, .002)*step(wl, p.y);
  vec3 cityC = vec3(.06, .05, .10);
  cityC += vec3(1., .75, .4)*step(.93, hash12(cell))*.35*step(p.y, city - .006);   // lit windows
  col = mix(col, cityC, cm);

  // the tower
  vec2 tw = tower(q);
  vec3 gold = mix(vec3(.95, .62, .22), vec3(1., .85, .5), smoothstep(.0, 1., tw.y));
  gold *= .7 + .4*noise(vec2(q.x*120., q.y*120.));          // lattice glimmer
  col = mix(col, gold, tw.x*step(wl, p.y));
  col += vec3(1., .7, .3)*exp(-abs(q.x)*12.)*.08*step(wl, p.y)*smoothstep(.95, .3, p.y);   // halo

  // the hourly sparkle: a 6 s burst of white flashes every 18 s
  float burst = smoothstep(0., .5, mod(t, 18.))*smoothstep(6., 5., mod(t, 18.));
  float fl = step(.75, hash12(cell + floor(t*8.)))*burst;
  col = mix(col, vec3(1., .98, .9), fl*tw.x*step(wl, p.y));

  // the Seine: reflection of everything above, broken by ripples
  if (p.y < wl){
    float depth = wl - p.y;
    float wob = (noise(vec2(p.x*4., p.y*60. - t*1.)) - .5)*.008*(1. + depth*5.);
    vec2 rp = vec2(p.x + wob, 2.*wl - p.y);
    vec2 rq = rp - vec2(.08, 0.);
    vec2 rt = tower(rq);
    vec3 refl = mix(vec3(.04, .05, .12), vec3(.08, .07, .14), depth*4.);
    float shimmer = .6 + .4*noise(vec2(p.x*40., p.y*200. + t*2.));
    refl = mix(refl, mix(vec3(.9, .55, .2), vec3(1.), fl*0.), rt.x*shimmer*.65);
    refl += vec3(1., .95, .85)*step(.75, hash12(cell + floor(t*8.)))*burst*rt.x*.5;
    float rcity = soft(rp.y - city, .002);
    refl += vec3(.5, .32, .2)*rcity*.18*(.6 + .4*noise(vec2(p.x*30., p.y*120. + t)));
    // a bateau-mouche gliding along with its lights
    float bx = mod(t*.03, uAspect + .6) - uAspect*.5 - .3;
    float boat = soft(sdBox(vec2(p.x - bx, p.y - wl + .03), vec2(.09, .010)), .003);
    refl = mix(refl, vec3(.05, .04, .07), boat);
    refl += vec3(1., .8, .5)*boat*step(.5, fract((p.x - bx)*60.))*step(abs(p.y - wl + .028), .004)*.8;
    col = refl;
    // embankment edge
    col = mix(col, vec3(.10, .08, .12), soft(abs(p.y - wl + .004) - .004, .002));
  }
  return col;
}
