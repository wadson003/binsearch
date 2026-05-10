class Node
  include Comparable
  attr_accessor :data, :left, :right

  def initialize(data)
    @data = data
    @left = nil
    @right = nil
  end

  def <=>(other)
    data <=> other.data
  end
end

class Tree
  attr_accessor :root

  def initialize(array)
    cleaned_array = array.uniq.sort
    @root = build_tree(cleaned_array)
  end

  def pretty_print(node = @root, prefix = '', is_left = true)
    pretty_print(node.right, "#{prefix}#{is_left ? '│   ' : '    '}", false) if node.right
    puts "#{prefix}#{is_left ? '└── ' : '┌── '}#{node.data}"
    pretty_print(node.left, "#{prefix}#{is_left ? '    ' : '│   '}", true) if node.left
  end

  def include?(value, node = @root)
    return false if node.nil?
    return true if node.data == value

    if value < node.data
      include?(value, node.left)
    else
      include?(value, node.right)
    end
  end

  def insert(value, node = @root)
    return Node.new(value) if node.nil?

    if value < node.data
      node.left = insert(value, node.left)
    elsif value > node.data
      node.right = insert(value, node.right)
    end
    node
  end

  def delete(value, node = @root)
    return node if node.nil?

    if value < node.data
      node.left = delete(value, node.left)
    elsif value > node.data
      node.right = delete(value, node.right)
    else
      return node.right if node.left.nil?
      return node.left if node.right.nil?

      successeur = min_value_node(node.right)
      node.data = successeur.data
      node.right = delete(successeur.data, node.right)
    end
    node
  end

  def level_order
    return to_enum(:level_order) unless block_given?
    return if @root.nil?

    queue = [@root]
    until queue.empty?
      current = queue.shift
      yield current.data
      queue << current.left unless current.left.nil?
      queue << current.right unless current.right.nil?
    end
    self
  end

  def inorder(node = @root, &block)
    return to_enum(:inorder) unless block_given?
    return if node.nil?

    inorder(node.left, &block)
    yield node.data
    inorder(node.right, &block)
    self
  end

  def preorder(node = @root, &block)
    return to_enum(:preorder) unless block_given?
    return if node.nil?

    yield node.data
    preorder(node.left, &block)
    preorder(node.right, &block)
    self
  end

  def postorder(node = @root, &block)
    return to_enum(:postorder) unless block_given?
    return if node.nil?

    postorder(node.left, &block)
    postorder(node.right, &block)
    yield node.data
    self
  end

  def height(value)
    node = find_node(value)
    return nil if node.nil?

    calculate_height(node)
  end

  def depth(value, node = @root, current_depth = 0)
    return nil if node.nil?
    return current_depth if node.data == value

    if value < node.data
      depth(value, node.left, current_depth + 1)
    else
      depth(value, node.right, current_depth + 1)
    end
  end

  def balanced?(node = @root)
    return true if node.nil?

    left_height = calculate_height(node.left)
    right_height = calculate_height(node.right)

    difference = (left_height - right_height).abs

    difference <= 1 && balanced?(node.left) && balanced?(node.right)
  end

  def rebalance
    elements = inorder.to_a
    @root = build_tree(elements)
  end

  private

  def build_tree(array)
    return nil if array.empty?

    mid = array.length / 2
    node = Node.new(array[mid])

    node.left = build_tree(array[0...mid])
    node.right = build_tree(array[mid + 1..-1])

    node
  end

  def min_value_node(node)
    current = node
    current = current.left until current.left.nil?
    current
  end

  def find_node(value, node = @root)
    return nil if node.nil?
    return node if node.data == value

    if value < node.data
      find_node(value, node.left)
    else
      find_node(value, node.right)
    end
  end

  
  def calculate_height(node)
    return -1 if node.nil?

    left_height = calculate_height(node.left)
    right_height = calculate_height(node.right)

    [left_height, right_height].max + 1
  end
end

# --- SCRIPT DE TEST ---

array = Array.new(15) { rand(1..100) }
puts "Tableau de départ : #{array}"
tree = Tree.new(array)

puts "\nStructure initiale de l'arbre :"
tree.pretty_print

puts "\nL'arbre est-il équilibré ? #{tree.balanced?}"

puts "\n--- Parcours de l'arbre ---"
puts "Par niveau (Level-order) : #{tree.level_order.to_a.join(', ')}"
puts "Pré-ordre (Preorder)     : #{tree.preorder.to_a.join(', ')}"
puts "Post-ordre (Postorder)   : #{tree.postorder.to_a.join(', ')}"
puts "Dans l'ordre (Inorder)   : #{tree.inorder.to_a.join(', ')}"

puts "\nAjout de nombres supérieurs à 100 pour déséquilibrer l'arbre..."
tree.insert(105)
tree.insert(120)
tree.insert(150)
tree.insert(180)

puts "\nNouvelle structure de l'arbre (déséquilibrée) :"
tree.pretty_print

puts "\nL'arbre est-il toujours équilibré ? #{tree.balanced?}"

puts "\nRééquilibrage de l'arbre en cours..."
tree.rebalance

puts "L'arbre est-il équilibré après rééquilibrage ? #{tree.balanced?}"
puts "\nStructure finale de l'arbre rééquilibré :"
tree.pretty_print

puts "\n--- Parcours de l'arbre après rééquilibrage ---"
puts "Par niveau (Level-order) : #{tree.level_order.to_a.join(', ')}"
puts "Pré-ordre (Preorder)     : #{tree.preorder.to_a.join(', ')}"
puts "Post-ordre (Postorder)   : #{tree.postorder.to_a.join(', ')}"
puts "Dans l'ordre (Inorder)   : #{tree.inorder.to_a.join(', ')}"