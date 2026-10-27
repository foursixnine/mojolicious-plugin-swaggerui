#!/usr/bin/env perl

use strict;
use warnings;

use Test::More;
use Test::Mojo;

use Mojolicious::Lite;

plugin 'SwaggerUI';

my $t = Test::Mojo->new();

$t->get_ok('/swagger-ui')
    ->status_is(200)
    ->content_like(qr/\A<!DOCTYPE[ ]html>/xms, 'page renders in standards mode')
    ->content_like(qr/queryConfigEnabled:\s*false/xms, 'url and configUrl query parameters are ignored')
    ->content_like(qr/validatorUrl:\s*null/xms, 'spec URL is not sent to validator.swagger.io');

done_testing();
