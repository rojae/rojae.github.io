#!/usr/bin/env ruby
#
# Posts in the life category belong to the life tab.
# Mark them hidden so they leave the home list, the feed and the recent update panel.
# A post can still return to the home list by setting hidden to false.

LIFE_CATEGORY = 'life'

Jekyll::Hooks.register :site, :post_read do |site|
  site.posts.docs.each do |post|
    next if post.data.key?('hidden')
    next unless Array(post.data['categories']).include?(LIFE_CATEGORY)

    post.data['hidden'] = true
  end
end
