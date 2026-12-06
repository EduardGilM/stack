// title: Cascada
// Un río baja serpenteando desde el valle entre montañas, llega al borde del
// acantilado y cae a una poza; la espuma hierve al pie, la bruma sube y el agua
// sigue su camino hacia nosotros.

float riverX(float y){ return .04*sin(y*14. + 1.) + .02*sin(y*31.); }

vec3 scene(vec2 p, float t, vec2 cell){
  float lip = .58, pool = .2, ridge = .80;

  // sky
  vec3 col = mix(vec3(.84, .90, .93), vec3(.52, .70, .86), smoothstep(.65, 1., p.y));
  col = mix(col, vec3(1.), smoothstep(.6, .8, fbm(vec2(p.x*1.5 - t*.02, p.y*4.))) * smoothstep(.8, .95, p.y) * .5);

  // distant mountains opening into a valley in the middle, where the river comes from
  float valley = smoothstep(.0, .45, abs(p.x));
  float m1 = ridge + .14*valley + .04*fbm(vec2(p.x*2.5, 1.));
  col = mix(col, vec3(.60, .70, .76), smoothstep(m1 + .006, m1 - .006, p.y));
  float m2 = ridge - .06 + .17*valley + .05*fbm(vec2(p.x*3.5, 4.));
  col = mix(col, vec3(.38, .52, .50), smoothstep(m2 + .006, m2 - .006, p.y));

  // the cliff edge is ragged and rises away from the notch the river has cut
  float fx0 = p.x - riverX(lip);
  float edgeY = lip + .05*smoothstep(.12, .7, abs(fx0)) + .035*(fbm(vec2(p.x*5., 9.)) - .5);

  // forested plateau above the cliff
  float forestTop = lip + .1 + .1*valley + .03*fbm(vec2(p.x*9., 2.));
  float forestN = fbm(p*vec2(16., 10.) + vec2(t*.02, 0.));
  vec3 forest = mix(vec3(.12, .28, .18), vec3(.30, .48, .28), forestN);
  forest = mix(forest, vec3(.45, .58, .55), smoothstep(lip, forestTop + .05, p.y)*.5);   // haze with distance
  col = mix(col, forest, smoothstep(forestTop + .008, forestTop - .008, p.y) * step(edgeY, p.y));

  // the river: thin far away, wider as it nears the lip, flowing toward us
  float k = clamp((p.y - lip) / (ridge - lip), 0., 1.);
  float rw = mix(.11, .006, pow(k, .7));
  float rd = abs(p.x - riverX(p.y)) - rw;
  if (p.y > lip && p.y < ridge + .02){
    float flow = noise(vec2((p.x - riverX(p.y))/rw*2., p.y*70. + t*2.2));
    vec3 rc = mix(vec3(.38, .58, .66), vec3(.82, .92, .96), smoothstep(.45, .85, flow));
    rc = mix(rc, vec3(.62, .74, .80), k*.6);
    col = mix(col, rc, smoothstep(.006, -.004, rd));
  }

  // the cliff face, with the fall in its notch
  float fw = .11 + (lip - p.y)*.06;
  float fx = p.x - riverX(lip);
  if (p.y <= edgeY && p.y > pool - .02){
    float rn = fbm(p*vec2(5., 9.));
    float cracks = fbm(p*vec2(18., 5.));                          // vertical fissures
    vec3 rock = mix(vec3(.26, .26, .27), vec3(.56, .53, .49), rn);
    rock *= .78 + .3*smoothstep(.3, .7, cracks);
    rock *= .94 + .06*sin(p.y*60. + rn*8.);                       // faint strata
    rock *= mix(.7, 1., smoothstep(edgeY - .08, edgeY - .01, p.y)) * .9 + .1;  // overhang shadow
    rock = mix(rock, vec3(.5, .58, .6), smoothstep(.2, .7, abs(p.x)/(uAspect*.5))*.25); // haze toward the sides
    float moss = smoothstep(.5, .75, fbm(p*vec2(7., 5.) + 3.));   // soft patches, not camo
    rock = mix(rock, vec3(.30, .42, .24), moss*.45);
    rock *= mix(.75, 1., smoothstep(pool, lip, p.y));             // darker near the wet base
    col = rock;

    // falling water
    float edge = fw + .012*sin(p.y*40. + t*3.);
    float inFall = smoothstep(edge + .006, edge - .006, abs(fx));
    float streak = .6*noise(vec2(fx*45., p.y*3. + t*2.4)) + .4*noise(vec2(fx*110., p.y*6. + t*4.));
    vec3 wc = mix(vec3(.45, .62, .70), vec3(.95, .98, 1.), smoothstep(.35, .8, streak));
    wc *= .8 + .2*smoothstep(edge, edge*.3, abs(fx));
    col = mix(col, wc, inFall);
    // wet sheen beside the fall
    col += vec3(.06, .08, .09) * smoothstep(edge + .05, edge, abs(fx)) * (1. - inFall);
  }
  // white lip where the river tips over
  col = mix(col, vec3(.9, .96, 1.), smoothstep(.02, 0., abs(p.y - lip)) * smoothstep(fw + .01, fw - .03, abs(fx)) * .6);

  // pool and the stream leaving it toward the viewer
  if (p.y <= pool){
    float dz = (pool - p.y) / pool;
    vec3 water = mix(vec3(.22, .45, .50), vec3(.10, .28, .32), dz);
    float rip = sin(length(vec2(fx*1.2, (p.y - pool)*4.))*55. - t*2.5);
    water += vec3(.12, .16, .16) * smoothstep(.6, 1., rip) * smoothstep(.6, .0, abs(fx));
    col = water;
    // rocky, mossy banks around a rounded basin, with the stream leaving toward us
    float basin = sdEllipse(vec2(fx, p.y - pool*.55), vec2(.55, pool*.62));
    float stream = abs(fx + .08*sin(p.y*12.)) - (.10 + .5*(pool - p.y));
    float wet = min(basin + .03*(fbm(p*9.) - .5), stream);
    vec3 bank = mix(vec3(.20, .30, .18), vec3(.42, .44, .36), fbm(p*vec2(10., 16.)));
    bank *= .8 + .2*smoothstep(0., pool, p.y);
    col = mix(col, bank, smoothstep(-.008, .008, wet));
    // rounded boulders
    float r = min(sdEllipse(p - vec2(-.30, .03), vec2(.16, .07)), sdEllipse(p - vec2(.38, .02), vec2(.2, .08)));
    r += (fbm(p*12.) - .5)*.03;
    vec3 boulder = mix(vec3(.20, .21, .22), vec3(.45, .44, .42), smoothstep(-.05, .05, p.y - .04));
    col = mix(col, boulder, smoothstep(.006, -.006, r));
  }

  // foam boiling at the foot of the fall
  float fd = length(vec2(fx/(fw*1.7), (p.y - pool)/.06));
  float foam = fbm(vec2(fx*12., p.y*12. - t*.9)) * smoothstep(1.4, .3, fd) * 1.3;
  col = mix(col, vec3(.95, .98, 1.), smoothstep(.25, .5, foam));

  // mist rising and drifting away
  float mist = fbm(vec2(fx*2.5 + .1*sin(t*.2), p.y*3. - t*.14));
  float mm = smoothstep(.45, .8, mist) * smoothstep(.55, pool, p.y) * smoothstep(.7, .05, abs(fx));
  col = mix(col, vec3(.88, .93, .96), mm*.75);

  col += sparkle(cell, t, .03, 3.) * smoothstep(fw*1.4, fw, abs(fx)) * step(pool - .05, p.y) * step(p.y, lip) * .5;
  return col;
}
