#!/usr/bin/env perl

use strict;
use warnings;

use Test::More;
use Test::Mojo;

use Mojolicious::Lite;

# --- Application deployed below a path prefix, as behind a reverse proxy
hook before_dispatch => sub {
    my $c = shift();
    $c->req()->url()->base()->path('/prefix/');
};

plugin 'SwaggerUI' => { url => '/api' };

my $t = Test::Mojo->new();

$t->get_ok('/swagger-ui')
    ->status_is(200)
    ->element_exists('link[rel="stylesheet"][href="/prefix/swagger-ui/swagger-ui.css"]')
    ->element_exists('script[src="/prefix/swagger-ui/swagger-ui-bundle.js"]')
    ->element_exists('script[src="/prefix/swagger-ui/swagger-ui-standalone-preset.js"]')
    ->content_like(qr{url:\s*"\\/prefix\\/api"}xms, 'spec url has the prefix');

$t->get_ok('/swagger-ui/swagger-ui-bundle.js')->status_is(200);

done_testing();
