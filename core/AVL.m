classdef AVL < handle
    properties (SetAccess = private)
        Root Node
    end

    methods
        function obj = Add(obj,val)
            node = Node(val);
            if isempty(obj.Root)
                obj.Root = node;
                return
            end

            stack = {};
            target = obj.Root;
            while ~isempty(target)
                stack{end+1} = target;
                if val >= target.Value
                    target = target.Right;
                else
                    target = target.Left;
                end
            end

            parent = stack{end};
            if val >= parent.Value
                parent.Right = node;
            else
                parent.Left = node;
            end

            for i = numel(stack):-1:1
                node = stack{i};
                node.Update();
                
                balance = node.Balance;
                if abs(balance) > 1
                    childside = sign(balance);

                    if childside > 0; child = node.Left;
                    else; child = node.Right; end

                    grandchildside = sign(child.Balance);

                    if childside ~= grandchildside
                        if grandchildside > 0; obj.RightRotate(child,node);
                        else; obj.LeftRotate(child,node); end
                    end

                    if i > 1; parent = stack{i-1};
                    else; parent = Node.empty; end

                    if childside > 0; obj.RightRotate(node,parent);
                    else; obj.LeftRotate(node,parent); end
                end    
            end
        end

        function val = Percentile(obj, q)
            arguments
                obj AVL
                q (1,1) double {mustBeBetween(q,0,1)} = 0.5
            end
            node = obj.Root;
            if isempty(node); return; end

            dir = 'Left'; altdir = 'Right';
            if q > 0.5
                dir = 'Right';
                altdir = 'Left';
                q = 1-q;
            end

            k = clip(round(node.Size * q),1,node.Size);

            val = NaN;
            while ~isempty(node)
                child = node.(dir);
                sz = 1;
                if ~isempty(child); sz = child.Size + 1; end

                if sz == k; val = node.Value; break; end
                if sz > k; node = node.(dir); continue; end
                k = k - sz; node = node.(altdir);
            end
        end
    end

    % Helper methods
    methods (Access = private)

        % Rotate left
        function LeftRotate(obj,node,parent)
            child = node.Right;
            grandchild = child.Left;

            node.Right = grandchild;
            child.Left = node;

            if ~isempty(parent)
                if parent.Left == node; parent.Left = child;
                else; parent.Right = child; end
            else
                obj.Root = child;
            end

            node.Update();
            child.Update();
        end

        % Rotate right
        function RightRotate(obj,node,parent)
            child = node.Left;
            grandchild = child.Right;

            node.Left = grandchild;
            child.Right = node;

            if ~isempty(parent)
                if parent.Left == node; parent.Left = child;
                else; parent.Right = child; end
            else
                obj.Root = child;
            end

            node.Update();
            child.Update();
        end
    end
end