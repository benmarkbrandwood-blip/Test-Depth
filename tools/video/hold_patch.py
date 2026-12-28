"""Holds one patch of a locked-camera clip at its first frame, to cover something the model invented there.
Used for Part 2's scene_after_watch (a second flame on the ice). The patch is set in the two h/w fractions below.
hold_patch.py IN.mp4 OUT.mp4"""
import subprocess,sys,numpy as np
from PIL import Image,ImageFilter
src,out=sys.argv[1:3]
w,h=map(int,subprocess.check_output(['ffprobe','-v','error','-select_streams','v','-show_entries','stream=width,height','-of','csv=p=0',src],text=True).strip().split(',')[:2])
v=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',src,'-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout,np.uint8).reshape(-1,h,w,3).astype(np.float32)
m=np.zeros((h,w),np.uint8); m[int(h*.855):,int(w*.455):int(w*.572)]=255
m=np.asarray(Image.fromarray(m).filter(ImageFilter.GaussianBlur(w/160))).astype(np.float32)[...,None]/255
r=v*(1-m)+v[0]*m
e=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s','%dx%d'%(w,h),'-r','24','-i','-','-c:v','libx264','-crf','14','-pix_fmt','yuv420p',out],stdin=subprocess.PIPE)
e.stdin.write(r.clip(0,255).astype(np.uint8).tobytes());e.stdin.close();e.wait();print(len(v),w,h)
