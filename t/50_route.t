#!/usr/bin/env perl

use strict;
use warnings;

use Test::More;
use Test::Mojo;

use Mojolicious::Lite;

plugin 'SwaggerUI' => { route => '/docs' };

my $t = Test::Mojo->new();

$t->get_ok('/docs')->status_is(200)->content_type_like(qr/text\/html/xms);
$t->get_ok('/swagger-ui')->status_is(404);

done_testing();
