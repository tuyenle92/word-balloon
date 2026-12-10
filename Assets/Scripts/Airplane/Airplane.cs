using UnityEngine;

public class Airplane : MonoBehaviour
{

    [SerializeField] private float speed = 0.5f;
    private Rigidbody2D rb;

    // Start is called once before the first execution of Update after the MonoBehaviour is created
    void Start()
    {
        speed = Random.Range(0.1f, 1f);
        rb = GetComponent<Rigidbody2D>();
    }

    void FixedUpdate()
    {
        if (rb == null)
            return;

        Vector2 direction = transform.right;

        rb.MovePosition(
            rb.position +
            direction * speed * Time.fixedDeltaTime
        );
    }

    void Update()
    {
        if (gameObject == null)
            return;
        
        float maxX = 2f;
        float maxY = 1f;
        Camera mainCam = Camera.main;

        Vector2 pos = mainCam.WorldToViewportPoint(transform.position);
        
        if (pos.x > maxX || pos.y > maxY)
        {
            Destroy(gameObject);
        }
    }
}
