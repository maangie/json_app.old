# 元のアプリと同じく {"array": [{"isbn": ..., "title": ...}, ...]} の形で返す
json.set! "array", @books do |book|
  json.extract! book, :isbn, :title
end
