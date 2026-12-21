# GreinerGens

This utility provides generators for [Rails] and some tools to generate [rake] files.

The **[Rails]** generators simplify my rails life. They

- insert the necessary stylesheets and adopt the `application.html.erb` for [simplecss].
- add the [slim][slim-rails] template and set the templating engine in `config/application.rb`.
- adds authorization classes
- add openapi controllers

[Rails]: https://rubyonrails.org/
[rake]: https://github.com/ruby/rake

The **Tools** enable you to create rake tasks for

- [Docker]
- [Container]

[Docker]: https://www.docker.com/
[Container]: https://github.com/apple/container

## Installation

Install the gem and add to the application's Gemfile by executing:

```bash
bundle add greiner_gens --github mmgreiner/greiner_gens --group development
```

or install the tool locally:

```bash
gem install specific_install
gem specific_install https://github.com/mmgreiner/greiner_gens
```

## Usage with Rails

- generate your rails application as usual with `rails new my-app`
- change into the rails app `cd my-app`
- add the gem with `bundle add greiner_gens --github mmgreiner/greiner_gens`

~~~bash
% bin/rails generate --help
Usage:
  bin/rails generate GENERATOR [args] [options]

General options:
  ...

Please choose a generator below.

Rails:
  application_record
  ...

Greiner:
  greiner:entraid
  greiner:openapi
  greiner:simplecss
  greiner:slim

Slim:
  slim:authentication
...
~~~

### Use [Slim][slim-rails]

~~~bash
bin/rails generate greiner:slim
     gemfile  slim-rails
         run  bundle install from "."
Bundle complete! 18 Gemfile dependencies, 119 gems now installed.
      insert  config/application.rb
~~~


### Use [simplecss]

~~~bash
bin/rails g greiner:simplecss
      insert  app/views/layouts/application.html.erb
        gsub  app/views/layouts/application.html.erb
~~~

There is an option which changes the color scheme for night to the colors of the Kanton Luzern, and adds
the logo of the Kanton Luzern, according to the [Corporate Design des Kantons Luzern](https://intranet.lu.ch/corporate/staatskanzlei/SitePages/Corporate-Design.aspx) (available only after login).

~~~bash
bin/rails g greiner:simplecss --luzern
~~~

### Use EntraID

This requires that `bin/rail generate authentication` has been run before.
It adds some additional files to work with EntraID, the authentication mechanism of Microsoft Azure.

```bash
% bin/rails g greiner:entraid
     gemfile  omniauth
     gemfile  omniauth_openid_connect
     gemfile  omniauth-rails_csrf_protection
         run  bundle update from "."
      create  config/initializers/entra.rb
      create  db/migrate/20261011221605_add_entra_to_users.rb
       route  get "/auth/:provider/callback", to: "omniauth_callbacks#create"
       route  get "/auth/failure", to: "omniauth_callbacks#failure"
        skip  .env
      append  app/views/sessions/new.html.slim
```

You then have to apply a migration with `bin/rails db:migrate`.

### Use the tools

```bash
Commands:
  greiner_gens container       # Generate Apple Container Rake tasks
  greiner_gens docker          # Generate Docker Rake tasks
  greiner_gens help [COMMAND]  # Describe available commands or one specific command
  greiner_gens rakefile        # Generate a standalone Rakefile. Options: --standard, --minitest
  greiner_gens tree            # Print a tree of all available commands
  ```

## Development

### developing generators and templates

It took me some time to understand the concept. Help is available in the [tutorial](https://guides.rubyonrails.org/generators.html#first-contact). In particular, I was fighting with how to get it running in rails. 
There are two tasks: code the generators and creating a gem.

#### Develop the generator

Create a dummy rails app and develop the generator in there.

~~~bash
% rails new qw-app --minimal
% cd qw-app
% rails g generator my-gen  
      create  lib/generators/my_gen
      create  lib/generators/my_gen/my_gen_generator.rb
      create  lib/generators/my_gen/USAGE
      create  lib/generators/my_gen/templates
      invoke  test_unit
      create    test/lib/generators/my_gen_generator_test.rb
% tree lib/generators
lib/generators
└── my_gen
    ├── USAGE
    ├── my_gen_generator.rb
    └── templates
~~~

You start coding in `my_gen_generator.rb` as shown in the [turorial](https://guides.rubyonrails.org/generators.html#creating-generators-with-generators).

#### Write the gem

Now I had to package this into a gem.

~~~bash
% bundle gem greiner_gens
% cd greiner_gens
% tree 
.
├── Gemfile
├── README.md
├── Rakefile
├── bin
│   ├── console
│   └── setup
├── lib
│   ├── greiner_gens
│   │   └── version.rb
│   └── greiner_gens.rb
├── greiner_gens.gemspec
└── sig
    └── greiner_gens.rbs
~~~

The trick here is that we have to tie it into `railstie`. To do this, add the file `railtie.rb` next to `version.rb`:

~~~ruby
require 'rails/railtie'

module GreinerGens
  class Railtie < Rails::Railtie
    generators do
      require 'generators/greiner/slim/slim_generator'
      require 'generators/greiner/simple_css/simple_css_generator'
    end
  end
end
~~~

Railtie also has to be called from `lib/greiner_gens.rb`:

~~~ruby {highlight=[2]}
require_relative "greiner_gens/version"
require_relative "greiner_gens/railtie" if defined?(Rails)

module GreinerGens
  class Error < StandardError; end
  # Your code goes here...
end

~~~

Note that we are using the module structure, which will give you two ruby generators called `greiner:slim` and `greiner:simplecss`. This results in the final folder structure:

~~~~
.
├── Gemfile
├── Gemfile.lock
├── README.md
├── Rakefile
├── bin
│   ├── console
│   └── setup
├── greiner_gens-0.1.0.gem
├── greiner_gens.gemspec
├── lib
│   ├── generators
│   │   └── greiner
│   │       ├── simplecss
│   │       │   └── simplecss_generator.rb
│   │       └── slim
│   │           └── slim_generator.rb
│   ├── greiner_gens
│   │   ├── railtie.rb
│   │   └── version.rb
│   └── greiner_gens.rb
└── sig
    └── greiner_gens.rbs
~~~~


Make sure that all these new files are also in your `git`, since the `gemspec` file uses `git ls-files` the package the files into the gem package.

Proceed with:

~~~bash
% gem build *gemspec
% gem install *gem
~~~

If you are unsure where this is installed locally, check:

~~~bash
% gem env path
% gem list | grep greiner_gens
% gem info greiner_gens
...
~~~

you should find your gem there.

## Testing

A good way to test it is to create a dummy rails application

```bash
cd ..
rails new test_greiner_gens
tree
├── greiner_gens
│   ├── greiner_gens-0.1.1.gem
│   ├── greiner_gens-0.1.2.gem
│   ├── greiner_gens-0.1.3.gem
│   ├── greiner_gens.gemspec
│   ├── ...
├── test_greiner_gens
cd test_greiner_gens
bundle add greiner_gens --path ../greiner_gens --group development
rails generate -h | grep greiner
  greiner:entra
  greiner:openapi
  greiner:simplecss
  greiner:slim
bin/rails generate greiner:slim
```

## Releasing

```
% bump patch
[master c94017d] v0.2.2
 1 file changed, 1 insertion(+), 1 deletion(-)
0.2.2
% gem_push=no bundle exec rake release
greiner_gens 0.2.2 built to pkg/greiner_gens-0.2.2.gem.
Tagged v0.2.2.
Pushed git commits and release tag.
```

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/mmgreiner/greiner_gens.

[simplecss]: https://simplecss.org/
[slim-rails]: https://github.com/slim-template/slim-rails/tree/master

