"""Read the two columns of eight race times at the 80th GOV display update."""
from PIL import Image
from run import HERE,require


def mask(im, x, y, rgb, width=8):
    return bytes(im.getpixel((x+i,y+j))==rgb for j in range(6) for i in range(width))


def fonts():
    # Manual transcriptions. Keep the glyphs tied to the two source frames.
    red=(255,0,0)
    white=(255,255,255)
    digits={}
    for name,labels in [("frames/00",["03'06\"05","03'12\"77","03'18\"52","03'23\"74","03'32\"24","03'31\"18"]),
                        ("test1/00",["00'02\"90"])]:
        with Image.open(HERE/"recorded"/name/"gov.png") as image:
            im=image.convert("RGB")
        for i,label in enumerate(labels):
            for k,char in enumerate(label):
                pixels=mask(im,80+160*(i//4)+8*k,56+40*(i%4),red)
                require(any(pixels) and digits.setdefault(pixels,char)==char,(name,label))
        if name=="frames/00":
            missing=mask(im,236,136,white,80)
    require(len(digits)==12 and any(missing),"reference text")
    return digits,missing


def verify_scores(folder,key,records,table):
    digits,missing=fonts()
    with Image.open(folder/"gov.png") as image:
        im=image.convert("RGB")
    for i,(_,flags,_,_,total,best) in enumerate(records):
        x,y=80+160*(i//4),56+40*(i%4)
        if mask(im,x-4,y,(255,255,255),80)==missing:
            label="NOT RANKED"
        else:
            label="".join(digits.get(mask(im,x+8*k,y,(255,0,0)),"?") for k in range(8))
        expected=("%02d'%02d\"%02d"%(total//4200,total//70%60,total%70*100//70)) if total else "NOT RANKED"
        require(label==expected,(key,i+1,expected,label))
        table.append([key,i+1,flags&1,total,best,expected,label,"PASS"])
