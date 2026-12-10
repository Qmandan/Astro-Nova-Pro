import tempfile, unittest
from pathlib import Path
from install_data import install,relative
class Tests(unittest.TestCase):
    def test_paths(self):
        self.assertEqual(str(relative('s136199.se1')),'ast136/s136199.se1')
        self.assertEqual(str(relative('se00433s.se1')),'ast0/se00433s.se1')
        self.assertIsNone(relative('../bad.se1'))
    def test_install(self):
        with tempfile.TemporaryDirectory() as d:
            a=Path(d)/'source'; b=Path(d)/'dest'; a.mkdir()
            p=a/'sepl_18.se1'; p.write_bytes(b'Swiss Ephemeris synthetic test')
            self.assertEqual(install(a,b)[0]['status'],'installed')
            self.assertEqual(install(a,b)[0]['status'],'unchanged')
            p.write_bytes(b'Swiss Ephemeris changed')
            self.assertEqual(install(a,b)[0]['status'],'conflict')
            p.write_bytes(b'<html>'); self.assertEqual(install(a,b)[0]['status'],'error')
            self.assertEqual((b/p.name).read_bytes(),b'Swiss Ephemeris synthetic test')
if __name__=='__main__': unittest.main()
