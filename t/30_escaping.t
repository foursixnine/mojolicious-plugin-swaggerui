#!/usr/bin/env perl

use strict;
use warnings;

use Test::More;
use Test::Mojo;

use File::Temp qw(tempdir);
use Mojo::File qw(path);
use Mojo::JSON qw(from_json);
use Mojo::URL;
use Mojolicious::Lite;

my $public = tempdir(CLEANUP => 1);
path($public, 'fav icon.png')->spew('x');
push(@{app->static()->paths()}, $public);

my $url = q{/spec?a=1&b="</script>\\};
plugin 'SwaggerUI' => {
    url     => $url,
    favicon => '/fav icon.png',
};

my $t = Test::Mojo->new();

$t->get_ok('/swagger-ui')
    ->status_is(200)
    ->content_unlike(qr{</script>\\}xms, 'url does not close the script element')
    ->element_exists('link[rel="icon"][href="/fav%20icon.png"]', 'favicon href is quoted and encoded');

my ($json) = $t->tx()->res()->body() =~ m{^\s*url:\s*(.+),\s*$}xm;
my $got = Mojo::URL->new(from_json("[$json]")->[0]);
is($got->path()->to_string(), '/spec', 'url path');
is($got->query()->param('b'), q{"</script>\\}, 'url query value survives encoding');

done_testing();
