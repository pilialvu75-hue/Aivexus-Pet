"""Run: python -m unittest luffy_gear_test (no Flutter installation needed)."""
from pathlib import Path
import unittest
from sprite_presets import AMBIENT_ORDER, PRESETS, LUFFY_STAGE_SLOTS, luffy_stage, load_preset


class LuffyGears(unittest.TestCase):
    def test_exact_rotation_and_sprite_tables(self):
        self.assertEqual(len(AMBIENT_ORDER),10)
        self.assertEqual(set(AMBIENT_ORDER),set(range(10)))
        self.assertEqual(tuple(k for k in AMBIENT_ORDER if k<7),(3,0,4,1,5,2,6))
        for scene in range(7,10):
            key=list(PRESETS)[LUFFY_STAGE_SLOTS[scene]]
            self.assertEqual(key,f'luffyGear{scene-5}')
            _,frames=load_preset(Path(__file__).parent,key)
            self.assertEqual(len(frames),22)
            rows=luffy_stage(scene)
            self.assertEqual(rows[0],(0,0,64))
            self.assertEqual(rows[-1],(0,0,64))
            for x,i,crop,*rest in rows:
                if crop: continue
                y,w,h,*fx=rest
                self.assertTrue(0<=i<22 and 0<=x<=192-w and 0<=y<=96-h)
                self.assertEqual(len(fx)%5,0)
                for j in range(0,len(fx),5):
                    a,b,c,d,_=fx[j:j+5]
                    self.assertTrue(0<=a<=192-c and 0<=b<=96-d)
    def test_transformation_actions(self):
        heat=luffy_stage(7)[3:29]
        self.assertEqual(len(heat)*120,3120)
        self.assertEqual({(r[0],r[3]) for r in heat},{(0,10)})
        self.assertEqual((heat[0][1],heat[-1][1]),(0,9))
        self.assertGreaterEqual(max(r[0] for r in luffy_stage(7)),100)
        # Read the transparent atlas: the fist shifts the silhouette upward,
        # without walking the shoulder/anchor position or touching the top.
        _,frames=load_preset(Path(__file__).parent,'luffyGear3')
        top=lambda frame: min(i//64 for i,p in enumerate(frame) if p!='0')
        self.assertGreater(top(frames[0])-top(frames[10]),9)
        self.assertGreater(top(frames[10]),0)
        bounces=[r[3] for r in luffy_stage(9)[9:36]]
        self.assertEqual([min(bounces[a:b]) for a,b in [(0,7),(7,16),(16,27)]],[15,9,0])


if __name__=='__main__':
    unittest.main()
