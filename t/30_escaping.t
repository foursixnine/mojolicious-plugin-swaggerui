#!/usr/bin/env perl

use strict;
use warnings;

use Test::More;
use Test::Mojo;

use File::Temp qw(tempdir);
use Mojo::File qw(path);
use Mojo::JSON qw(from_json);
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
    ->element_exists('link[rel="icon"][href="/fav icon.png"]', 'favicon href is quoted');

my ($json) = $t->tx()->res()->body() =~ m{^\s*url:\s*(.+),\s*$}xm;
is(from_json("[$json]")->[0], $url, 'url is a JSON string with the configured value');

done_testing();
