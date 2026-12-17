"""Reassemble both DOS grid configurations and compare all patch metadata."""
from common import HERE,verify,require,new_cli
import drive_contacts

if __name__=='__main__':
    args=new_cli(__doc__).parse_args()
    root=args.output
    root.mkdir(parents=True)
    for n in (4400,5950):
        args.output=root/str(n)
        args.output.mkdir()
        drive_contacts.CAP=n
        binary,report=drive_contacts.build(args)
        for run in (['chase'] if n==5950 else ['grid1','bend','early']):
            require(report==verify.read_json(HERE/'recorded'/run/'probe-binary.json'),run)
        print(n,report['experiment_sha256'])
