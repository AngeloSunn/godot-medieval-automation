extends TestCase


func test_someone_without_work_stays_where_they_are() -> void:
	var person: Person = Person.new()
	person.place = Vector2(2.5, 3.5)
	person.advance(1.0)
	person.leave()
	assert_eq(person.place, Vector2(2.5, 3.5))
