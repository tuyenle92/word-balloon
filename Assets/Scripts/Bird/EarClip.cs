using System;
using System.Collections.Generic;
using UnityEngine;

public static class EarClipping
{
    public static int[] Triangulate(Vector3[] vertices)
    {
        int count = vertices.Length;

        if (count < 3)
            return Array.Empty<int>();

        List<int> remaining = new List<int>();
        List<int> triangles = new List<int>();

        for (int i = 0; i < count; i++)
            remaining.Add(i);

        // Ensure counterclockwise polygon orientation.
        if (SignedArea(vertices) < 0f)
            remaining.Reverse();

        while (remaining.Count > 3)
        {
            bool earFound = false;

            for (int i = 0; i < remaining.Count; i++)
            {
                int prev = remaining[
                    (i - 1 + remaining.Count)
                    % remaining.Count
                ];

                int curr = remaining[i];

                int next = remaining[
                    (i + 1) % remaining.Count
                ];

                Vector2 a = vertices[prev];
                Vector2 b = vertices[curr];
                Vector2 c = vertices[next];

                // Condition 1: convex vertex.
                if (!IsConvex(a, b, c))
                    continue;

                // Condition 2: empty triangle.
                bool containsVertex = false;

                foreach (int index in remaining)
                {
                    if (index == prev ||
                        index == curr ||
                        index == next)
                        continue;

                    if (PointInTriangle(
                        vertices[index], a, b, c))
                    {
                        containsVertex = true;
                        break;
                    }
                }

                if (containsVertex)
                    continue;

                // Valid ear.
                // Clockwise winding for Unity.
                triangles.Add(prev);
                triangles.Add(next);
                triangles.Add(curr);

                remaining.RemoveAt(i);

                earFound = true;
                break;
            }

            if (!earFound)
            {
                Debug.LogError(
                    "Triangulation failed. Check polygon."
                );

                return Array.Empty<int>();
            }
        }

        // Add the final triangle.
        triangles.Add(remaining[0]);
        triangles.Add(remaining[2]);
        triangles.Add(remaining[1]);

        return triangles.ToArray();
    }

    private static float Cross(Vector2 u, Vector2 v)
    {
        return u.x * v.y - u.y * v.x;
    }

    private static bool IsConvex(
        Vector2 a, Vector2 b, Vector2 c)
    {
        return Cross(b - a, c - b) > 0f;
    }

    private static bool PointInTriangle(
        Vector2 p,
        Vector2 a,
        Vector2 b,
        Vector2 c)
    {
        return Cross(b - a, p - a) >= 0f &&
               Cross(c - b, p - b) >= 0f &&
               Cross(a - c, p - c) >= 0f;
    }

    private static float SignedArea(Vector3[] vertices)
    {
        float area = 0f;

        for (int i = 0; i < vertices.Length; i++)
        {
            Vector3 a = vertices[i];

            Vector3 b = vertices[
                (i + 1) % vertices.Length
            ];

            area += a.x * b.y - b.x * a.y;
        }

        return area * 0.5f;
    }
}