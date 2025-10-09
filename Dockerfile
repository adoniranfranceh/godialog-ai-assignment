ARG RUBY_VERSION=3.3.6
FROM ruby:${RUBY_VERSION}

WORKDIR /app

RUN apt-get update -y

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .

CMD ["rails", "server", "-b", "0.0.0.0"]
