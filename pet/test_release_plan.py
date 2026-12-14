import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from release_plan import plan

class PlanTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.file=Path(self.tmp.name)/'intent.json'
        self.file.write_text(json.dumps(dict(version_code=172,previous_code=171,nonce='pet-172-reference-animations-safeguard',scope='ranma-akane-shampoo')))
        self.sha='2'*40
        self.prev='1'*40

    def fakegit(self, *args, tag=171, feed=171, changed=True):
        if args[0]=='rev-parse': return self.sha
        if args[0]=='diff': return str(self.file) if changed else ''
        if args[0]=='ls-remote': return f'abc\trefs/tags/v0.1.0-preview.{tag}'
        if args[0]=='fetch': return ''
        if args[0]=='show': return json.dumps(dict(versionCode=feed,version=f'0.1.{feed}', certificate_sha256='a'*64))
        self.fail(args)

    def test_exact_candidate_and_release_get_reserved_version(self):
        with patch('release_plan.git', side_effect=self.fakegit):
            for event,ref in [('pull_request','refs/pull/20/merge'),('push','refs/heads/main')]:
                self.assertEqual(plan(175,event,ref,self.sha,self.prev,str(self.file),cert='a'*64)[0],172)

    def test_unrelated_push_uses_real_run(self):
        with patch('release_plan.git', side_effect=lambda *a:self.fakegit(*a,changed=False)):
            self.assertEqual(plan(175,'push','refs/heads/main',self.sha,self.prev,str(self.file)),(175,''))

    def test_already_spent_tag_or_ahead_feed_is_refused(self):
        for opts in ({'tag':172},{'feed':172}):
            with patch('release_plan.git', side_effect=lambda *a:self.fakegit(*a,**opts)), self.assertRaises(ValueError):
                plan(175,'push','refs/heads/main',self.sha,self.prev,str(self.file))

    def test_signing_rotation_refused(self):
        with patch('release_plan.git', side_effect=self.fakegit),self.assertRaises(ValueError):
            plan(175,'push','refs/heads/main',self.sha,self.prev,str(self.file),cert='b'*64)
